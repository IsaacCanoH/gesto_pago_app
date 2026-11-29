import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gesto_pago_app/app/desktop/desktop_theme.dart';
import 'package:gesto_pago_app/app/theme.dart';

import 'support/app_fixtures.dart';

import 'package:gesto_pago_app/core/network/api_client.dart';
import 'package:gesto_pago_app/features/auth/data/auth_repository.dart';
import 'package:gesto_pago_app/features/auth/data/models/auth_challenge.dart';
import 'package:gesto_pago_app/features/auth/data/models/auth_session.dart';
import 'package:gesto_pago_app/features/auth/data/models/session_conflict.dart';
import 'package:gesto_pago_app/features/auth/presentation/pages/two_factor_page.dart';
import 'package:gesto_pago_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:gesto_pago_app/features/auth/presentation/widgets/session_conflict_panel.dart';

Map<String, dynamic> conflictData() => {
  'confirmacion': 'A' * 43,
  'expiraEn': DateTime.now().add(const Duration(minutes: 2)).toIso8601String(),
  'plataformaActiva': 'WEB',
};
AuthSession session([String token = 'jwt-prueba']) => AuthSession(
  token: token,
  expiresAt: DateTime.now().add(const Duration(minutes: 10)),
);
AuthChallenge challenge() => AuthChallenge.fromJson({
  'idVerificacion': 'reto',
  'expiraEn': DateTime.now().add(const Duration(minutes: 5)).toIso8601String(),
  'metodo': 'TOTP',
  'requiereVinculacion': false,
});

void main() {
  test('no acepta una confirmación inválida o vencida como sesión activa', () {
    for (final data in [
      {...conflictData(), 'confirmacion': 'corta'},
      {...conflictData(), 'expiraEn': DateTime(2000).toIso8601String()},
      {...conflictData(), 'plataformaActiva': 'OTRA'},
      <String, dynamic>{},
    ]) {
      expect(() => SessionConflict.fromJson(data), throwsFormatException);
    }
  });

  testWidgets(
    'monitor agrupa consultas, pausa oculto y detecta revocación al volver',
    (tester) async {
      final auth = _SessionRepository();
      final sessions = SessionViewModel(auth);
      addTearDown(sessions.dispose);
      sessions.start(session());
      await tester.pump(const Duration(seconds: 15));
      expect(auth.checks, 1);
      final one = sessions.checkActive();
      final two = sessions.checkActive();
      expect(auth.checks, 1);
      auth.check.complete();
      await tester.pump();
      await Future.wait([one, two]);
      sessions.setForeground(false);
      await tester.pump(const Duration(seconds: 45));
      expect(auth.checks, 1);
      auth.check = Completer<void>();
      sessions.setForeground(true);
      await tester.pump();
      expect(auth.checks, 2);
      auth.check.completeError(
        const ApiException(
          'Sesión reemplazada',
          statusCode: 401,
          reason: 'SESION_SUSTITUIDA',
        ),
      );
      await tester.pump();
      expect(sessions.current, isNull);
      expect(
        sessions.notice,
        'Tu sesión se cerró porque continuaste en otro dispositivo.',
      );
      await tester.pump(const Duration(seconds: 30));
      expect(auth.checks, 2);
    },
  );

  testWidgets(
    'una caída de red no cierra sesión y una respuesta vieja no cierra otra nueva',
    (tester) async {
      final auth = _SessionRepository();
      final sessions = SessionViewModel(auth);
      addTearDown(sessions.dispose);
      sessions.start(session());
      final offline = sessions.checkActive();
      await tester.pump();
      auth.check.completeError(const ApiException('Sin conexión'));
      await offline;
      expect(sessions.current, isNotNull);
      auth.check = Completer<void>();
      final old = sessions.checkActive();
      await tester.pump();
      sessions.start(session('otra-sesion'));
      auth.check.completeError(
        const ApiException(
          'Sesión reemplazada',
          statusCode: 401,
          reason: 'SESION_SUSTITUIDA',
        ),
      );
      await old;
      expect(sessions.current?.token, 'otra-sesion');
      expect(sessions.notice, isNull);
      sessions.clear();
    },
  );

  testWidgets(
    'la app visible vuelve al login sin interacción y comprueba al reanudar',
    (tester) async {
      final client = _LifecycleClient();
      await tester.pumpWidget(fixtureApp(client));
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'cliente@gmail.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'Clave1!A');
      await tester.tap(find.text('Iniciar sesión'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, '123456');
      await tester.pumpAndSettle();
      expect(find.text('Recargas y pagos de servicios'), findsOneWidget);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      await tester.pump(const Duration(seconds: 30));
      expect(client.checks, 0);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(client.checks, 1);
      client.revoked = true;
      await tester.pump(const Duration(seconds: 15));
      await tester.pumpAndSettle();
      expect(find.text('Iniciar sesión'), findsOneWidget);
      expect(
        find.text('Tu sesión se cerró porque continuaste en otro dispositivo.'),
        findsOneWidget,
      );
      expect(find.text('Recargas y pagos de servicios'), findsNothing);
      expect(client.checks, 2);
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Sesión cerrada'), findsOneWidget);
      expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField).first)
            .controller!
            .text,
        'cliente@gmail.com',
      );
      await tester.tap(find.text('Entendido'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 30));
      expect(find.byType(AlertDialog), findsNothing);
      expect(
        find.text('Tu sesión se cerró porque continuaste en otro dispositivo.'),
        findsNothing,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  for (final width in [320.0, 1200.0]) {
    for (final scale in [1.0, 1.6]) {
      testWidgets(
        'confirmación legible sin duplicar reemplazo $width / $scale',
        (tester) async {
          tester.view.physicalSize = Size(width, 900);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final auth = _ConflictRepository();
          AuthSession? result;
          await tester.pumpWidget(
            MaterialApp(
              theme: width > 700 ? desktopTheme() : gestoPagoTheme(),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: Builder(
                builder: (context) => Scaffold(
                  body: TextButton(
                    onPressed: () async {
                      result = await Navigator.of(context).push<AuthSession>(
                        MaterialPageRoute(
                          builder: (_) => TwoFactorPage(
                            repository: auth,
                            challenge: challenge(),
                          ),
                        ),
                      );
                    },
                    child: const Text('Abrir verificación'),
                  ),
                ),
              ),
            ),
          );
          await tester.tap(find.text('Abrir verificación'));
          await tester.pumpAndSettle();
          await tester.enterText(find.byType(TextField), '123456');
          await tester.pumpAndSettle();
          expect(auth.verifications, 1);
          expect(find.text('Sesión activa'), findsOneWidget);
          expect(
            find.text('Ya tienes una sesión activa en la web.'),
            findsOneWidget,
          );
          expect(find.byType(TextField), findsNothing);
          final confirm = find.text('Cerrar sesión anterior y continuar aquí');
          await tester.ensureVisible(confirm);
          await tester.tap(confirm);
          await tester.tap(confirm);
          await tester.pump();
          expect(auth.replacements, 1);
          auth.replacement.complete(session('sesion-nueva'));
          await tester.pumpAndSettle();
          expect(result?.token, 'sesion-nueva');
          expect(find.text('Sesión activa'), findsNothing);
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox.shrink());
        },
      );
    }
  }

  testWidgets('cancelar conserva la sesión anterior y vuelve al login', (
    tester,
  ) async {
    final auth = _ConflictRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) =>
                      TwoFactorPage(repository: auth, challenge: challenge()),
                ),
              ),
              child: const Text('Login'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '123456');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Cancelar'));
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(auth.cancellations, 1);
    expect(auth.replacements, 0);
    expect(find.text('Login'), findsOneWidget);
    expect(find.byType(SessionConflictPanel), findsNothing);
  });
}

class _SessionRepository extends AuthRepository {
  _SessionRepository() : super(const ApiClient(null));
  var check = Completer<void>();
  int checks = 0;
  @override
  Future<void> checkSession(String token) {
    checks++;
    return check.future;
  }
}

class _ConflictRepository extends AuthRepository {
  _ConflictRepository() : super(const ApiClient(null));
  final replacement = Completer<AuthSession>();
  int verifications = 0;
  int replacements = 0;
  int cancellations = 0;
  @override
  Future<AuthSession> verify(String id, String code) async {
    verifications++;
    throw SessionConflict.fromJson(conflictData());
  }

  @override
  Future<AuthSession> replaceSession(String confirmation) {
    expect(confirmation, 'A' * 43);
    replacements++;
    return replacement.future;
  }

  @override
  Future<void> cancelReplacement(String confirmation) async {
    cancellations++;
  }
}

class _LifecycleClient extends AppFixtureClient {
  int checks = 0;
  bool revoked = false;
  @override
  Future<Map<String, dynamic>> get(String path, {required String token}) async {
    if (path == 'auth/sesion') {
      checks++;
      if (revoked) {
        throw const ApiException(
          'Sesión sustituida',
          statusCode: 401,
          reason: 'SESION_SUSTITUIDA',
        );
      }
      return {
        'codigo': 0,
        'datos': {'activa': true},
      };
    }
    return super.get(path, token: token);
  }
}
