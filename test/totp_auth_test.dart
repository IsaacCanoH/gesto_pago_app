import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gesto_pago_app/app/app.dart';
import 'package:gesto_pago_app/core/network/api_client.dart';
import 'package:gesto_pago_app/features/auth/data/auth_repository.dart';
import 'package:gesto_pago_app/features/auth/data/models/auth_challenge.dart';
import 'package:gesto_pago_app/features/auth/presentation/view_models/two_factor_view_model.dart';
import 'package:gesto_pago_app/features/registration/domain/models/registration_field.dart';
import 'package:gesto_pago_app/features/registration/domain/validation/registration_validator.dart';
import 'package:qr_flutter/qr_flutter.dart';

const setupKey = 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ';
const setupUri =
    'otpauth://totp/Gesto%20Pago%3Acliente%40gmail.com?secret=$setupKey&issuer=Gesto%20Pago&algorithm=SHA1&digits=6&period=30';

Map<String, dynamic> challengeJson({bool enroll = true}) => {
  'idVerificacion': 'reto-totp',
  'expiraEn': DateTime.now().add(const Duration(minutes: 5)).toIso8601String(),
  'metodo': 'TOTP',
  'requiereVinculacion': enroll,
  if (enroll) 'claveConfiguracion': setupKey,
  if (enroll) 'uriConfiguracion': setupUri,
};

class TotpClient extends ApiClient {
  TotpClient({this.enroll = true}) : super(null);
  final bool enroll;
  final requests = <(String, Map<String, Object>)>[];
  var response = Completer<Map<String, dynamic>>();

  @override
  Future<Map<String, dynamic>> post(
    String path,
    Map<String, Object> body, {
    String? token,
    Duration timeout = const Duration(seconds: 15),
  }) async {
    requests.add((path, body));
    if (path == 'auth/totp/login') {
      return {'codigo': 0, 'datos': challengeJson(enroll: enroll)};
    }
    if (path == 'auth/2fa/verificar') return response.future;
    throw StateError('Solicitud inesperada: $path');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('lee TOTP sin reenvío y exige que QR y clave correspondan', () {
    final setup = AuthChallenge.fromJson(challengeJson());
    expect(setup.isTotp, isTrue);
    expect(setup.resendAt, isNull);
    expect(setup.enrollment?.key, setupKey);
    expect(setup.enrollment?.account, 'Gesto Pago:cliente@gmail.com');
    expect(
      AuthChallenge.fromJson(challengeJson(enroll: false)).enrollment,
      isNull,
    );
    for (final invalid in [
      {...challengeJson(), 'metodo': 'DESCONOCIDO'},
      {...challengeJson(), 'claveConfiguracion': '123456'},
      {
        ...challengeJson(),
        'uriConfiguracion': setupUri.replaceAll('digits=6', 'digits=8'),
      },
      {
        ...challengeJson(),
        'uriConfiguracion': setupUri.replaceAll('otpauth:', 'https:'),
      },
      {
        ...challengeJson(),
        'uriConfiguracion': setupUri.replaceAll(
          setupKey,
          'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA',
        ),
      },
      {...challengeJson(), 'requiereVinculacion': false},
      {...challengeJson(enroll: false), 'requiereVinculacion': true},
    ]) {
      expect(() => AuthChallenge.fromJson(invalid), throwsFormatException);
    }
  });

  test(
    'solicita TOTP por HTTP y conserva ceros al confirmar el reto',
    () async {
      final client = TotpClient();
      final repository = AuthRepository(client, useAuthenticator: true);
      final challenge = await repository.signIn(
        'cliente@gmail.com',
        'ClaveSegura1!',
      );
      expect(client.requests.single.$1, 'auth/totp/login');
      final pending = repository.verify(challenge.id, '012345');
      client.response.complete({
        'codigo': 0,
        'datos': {
          'token': 'jwt-verificado',
          'expiraEn': DateTime.now()
              .add(const Duration(hours: 1))
              .toIso8601String(),
        },
      });
      expect((await pending).token, 'jwt-verificado');
      expect(client.requests.last.$1, 'auth/2fa/verificar');
      expect(client.requests.last.$2, {
        'idVerificacion': 'reto-totp',
        'codigo': '012345',
        'plataforma': 'MOVIL',
      });
    },
  );

  test(
    'impide reenvío, códigos incompletos y solicitudes duplicadas',
    () async {
      final client = TotpClient();
      final model = TwoFactorViewModel(
        AuthRepository(client, useAuthenticator: true),
        AuthChallenge.fromJson(challengeJson()),
      );
      addTearDown(model.dispose);
      expect(model.canResend, isFalse);
      expect(await model.resend(), isFalse);
      expect(await model.verify('12345'), isNull);
      expect(client.requests, isEmpty);
      final pending = model.verify('012345');
      expect(model.verifying, isTrue);
      expect(await model.verify('012345'), isNull);
      expect(client.requests, hasLength(1));
      client.response.completeError(
        const ApiException('Código inválido', statusCode: 401),
      );
      expect(await pending, isNull);
      expect(model.error, contains('código actual de Google Authenticator'));
      expect(model.canVerify, isTrue);
    },
  );

  test(
    'un bloqueo impide nuevos envíos y un reto vencido exige otro acceso',
    () async {
      final client = TotpClient();
      final model = TwoFactorViewModel(
        AuthRepository(client),
        AuthChallenge.fromJson(challengeJson(enroll: false)),
      );
      addTearDown(model.dispose);
      final pending = model.verify('012345');
      client.response.completeError(
        const ApiException('Límite', statusCode: 429),
      );
      expect(await pending, isNull);
      expect(model.error, contains('10 minutos'));
      expect(model.canVerify, isFalse);
      final expired = TwoFactorViewModel(
        AuthRepository(client),
        AuthChallenge.fromJson({
          ...challengeJson(enroll: false),
          'expiraEn': DateTime.now()
              .subtract(const Duration(seconds: 1))
              .toIso8601String(),
        }),
      );
      addTearDown(expired.dispose);
      expect(expired.needsNewLogin, isTrue);
      expect(await expired.verify('012345'), isNull);
      expect(client.requests, hasLength(1));
    },
  );

  test('un reto ya verificado no vuelve a enviar solicitudes aunque llegue otra activación', () async {
    final client = TotpClient(enroll: false);
    final model = TwoFactorViewModel(
      AuthRepository(client),
      AuthChallenge.fromJson(challengeJson(enroll: false)),
    );
    addTearDown(model.dispose);
    client.response.complete({
      'codigo': 0,
      'datos': {
        'token': 'sesion-verificada',
        'expiraEn': DateTime.now()
            .add(const Duration(hours: 1))
            .toIso8601String(),
      },
    });
    expect((await model.verify('012345'))?.token, 'sesion-verificada');
    expect(await model.verify('012345'), isNull);
    expect(await model.verify('654321'), isNull);
    expect(model.canVerify, isFalse);
    expect(client.requests, hasLength(1));
  });

  test('restringe Gmail solo en el registro con un mensaje claro', () {
    final validator = RegistrationValidator();
    String? email(String value) => validator.validate(RegistrationField.email, {
      RegistrationField.email: value,
    });
    expect(email('cliente@gmail.com'), isNull);
    expect(email('cliente@GMAIL.COM'), isNull);
    expect(email('cliente@outlook.com'), contains('@gmail.com'));
    expect(email('cliente@gmail.com.ejemplo.com'), isNotNull);
    expect(email('cliente@gmail'), isNotNull);
  });

  testWidgets(
    'muestra QR y clave manual, copia la clave y valida antes de verificar',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      final client = TotpClient();
      await tester.pumpWidget(
        GestoPagoApp(
          authRepository: AuthRepository(client, useAuthenticator: true),
        ),
      );
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'cliente@gmail.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'ClaveSegura1!');
      await tester.tap(find.text('Iniciar sesión'));
      await tester.pumpAndSettle();
      expect(find.text('Configura tu autenticador'), findsOneWidget);
      expect(find.byType(QrImageView), findsOneWidget);
      expect(find.text(setupKey), findsOneWidget);
      expect(find.text('O'), findsOneWidget);
      expect(find.textContaining('Reenviar código'), findsNothing);
      await tester.ensureVisible(find.text('Copiar clave'));
      await tester.tap(find.text('Copiar clave'));
      await tester.pumpAndSettle();
      expect(copied, setupKey);
      expect(find.text('Clave copiada'), findsOneWidget);
      final button = find.text('Vincular y continuar');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.text('Ingresa los seis dígitos del código.'), findsOneWidget);
      expect(client.requests, hasLength(1));
      await tester.enterText(find.byType(TextField).last, '012345');
      await tester.pump();
      expect(find.text('Verificando…'), findsOneWidget);
      await tester.tap(find.text('Verificando…'));
      expect(client.requests, hasLength(2));
      client.response.completeError(
        const ApiException('Inválido', statusCode: 401),
      );
      await tester.pumpAndSettle();
      expect(
        find.textContaining('código actual de Google Authenticator'),
        findsOneWidget,
      );
      expect(find.text('Recargas y pagos de servicios'), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'verifica al completar seis dígitos y permite reintentar con el botón sin duplicar envíos',
    (tester) async {
      final client = TotpClient(enroll: false);
      await tester.pumpWidget(
        GestoPagoApp(
          authRepository: AuthRepository(client, useAuthenticator: true),
        ),
      );
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'cliente@gmail.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'ClaveSegura1!');
      await tester.tap(find.text('Iniciar sesión'));
      await tester.pumpAndSettle();
      final input = find.byType(TextField).last;
      final manualSubmit = tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Verificar código'),
          )
          .onPressed!;
      final keyboardSubmit = tester.widget<TextField>(input).onSubmitted!;
      await tester.enterText(input, '01234');
      expect(client.requests, hasLength(1));
      await tester.enterText(input, '012345');
      manualSubmit();
      keyboardSubmit('012345');
      await tester.pump();
      expect(client.requests, hasLength(2));
      expect(client.requests.last.$2['codigo'], '012345');
      await tester.tap(find.text('Verificando…'));
      expect(client.requests, hasLength(2));
      client.response.completeError(const ApiException('Sin conexión'));
      await tester.pumpAndSettle();
      expect(find.text('Sin conexión'), findsOneWidget);
      expect(client.requests, hasLength(2));
      expect(tester.widget<TextField>(input).controller!.text, '012345');
      client.response = Completer<Map<String, dynamic>>();
      await tester.ensureVisible(find.text('Verificar código'));
      await tester.tap(find.text('Verificar código'));
      await tester.pump();
      expect(client.requests, hasLength(3));
      expect(client.requests.last.$2['codigo'], '012345');
      await tester.tap(find.text('Verificando…'));
      expect(client.requests, hasLength(3));
      client.response.completeError(
        const ApiException('Código inválido', statusCode: 401),
      );
      await tester.pumpAndSettle();
      expect(
        find.textContaining('código actual de Google Authenticator'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'el acceso siguiente pide el código sin volver a mostrar la clave',
    (tester) async {
      final client = TotpClient(enroll: false);
      await tester.pumpWidget(
        GestoPagoApp(
          authRepository: AuthRepository(client, useAuthenticator: true),
        ),
      );
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'cliente@gmail.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'ClaveSegura1!');
      await tester.tap(find.text('Iniciar sesión'));
      await tester.pumpAndSettle();
      expect(find.text('Verificación en dos pasos'), findsOneWidget);
      expect(find.byType(QrImageView), findsNothing);
      expect(find.text('Copiar clave'), findsNothing);
      expect(find.textContaining('Reenviar código'), findsNothing);
      expect(find.text('Verificar código'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
