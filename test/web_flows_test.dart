import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gesto_pago_app/features/catalog/data/models/product.dart';
import 'package:gesto_pago_app/features/registration/presentation/widgets/registration_fields.dart';

import 'support/app_fixtures.dart';
import 'support/registration_fixtures.dart';

Future<void> click(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> login(WidgetTester tester) async {
  await tester.enterText(
    find.byType(TextFormField).at(0),
    'cliente@example.com',
  );
  await tester.enterText(find.byType(TextFormField).at(1), 'ClaveSegura1!');
  await click(tester, find.text('Iniciar sesión'));
  await tester.enterText(find.byType(TextField).last, '123456');
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'web vincula con QR o clave, valida y no vuelve a mostrar el secreto',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final client = AppFixtureClient(enroll: true);
      await tester.pumpWidget(fixtureApp(client));
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'cliente@example.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'ClaveSegura1!');
      await click(tester, find.text('Iniciar sesión'));
      expect(find.text('Configura tu autenticador'), findsOneWidget);
      expect(find.text('Escanear código QR'), findsOneWidget);
      expect(find.text('Introducir clave de configuración'), findsOneWidget);
      expect(find.textContaining('Reenviar código'), findsNothing);
      await tester.enterText(find.byType(TextField).last, '000000');
      await tester.pumpAndSettle();
      expect(
        find.textContaining('código actual de Google Authenticator'),
        findsOneWidget,
      );
      expect(find.text('Recargas y pagos de servicios'), findsNothing);
      await tester.enterText(find.byType(TextField).last, '123456');
      await tester.pumpAndSettle();
      expect(find.text('Recargas y pagos de servicios'), findsOneWidget);
      await click(tester, find.text('Cerrar sesión'));
      await login(tester);
      expect(find.text('Recargas y pagos de servicios'), findsOneWidget);
      expect(find.text('Copiar clave'), findsNothing);
      expect(
        client.requests.where((path) => path == 'auth/totp/login'),
        hasLength(2),
      );
      expect(
        client.requests.where((path) => path == 'auth/2fa/reenviar'),
        isEmpty,
      );
      expect(tester.takeException(), isNull);
    },
    skip: !kIsWeb,
  );

  testWidgets(
    'web completa acceso, compra, consulta, historial, cuentas sin cancelación y logout',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1568, 1003));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final client = AppFixtureClient();
      await tester.pumpWidget(fixtureApp(client));
      await click(tester, find.text('Iniciar sesión'));
      expect(client.requests.where((path) => path == 'clientes'), isEmpty);
      expect(find.text('Ingresa tu correo electrónico.'), findsOneWidget);
      await login(tester);
      expect(find.text('Recargas y pagos de servicios'), findsOneWidget);
      expect(find.text('Mariana López Cruz'), findsOneWidget);
      expect(find.text('cliente@example.com'), findsNothing);
      expect(find.text('Página 1 de 2'), findsOneWidget);
      await click(tester, find.text('Siguiente'));
      expect(find.text('Página 2 de 2'), findsOneWidget);
      await click(tester, find.text('Anterior'));
      await click(tester, find.text('Recargas'));
      await click(tester, find.text('Ver detalle').first);
      await click(tester, find.text('Revisar compra'));
      expect(find.text('Selecciona un importe.'), findsOneWidget);
      final dropdown = find.byType(DropdownButtonFormField<ProductOffer>).first;
      await click(tester, dropdown);
      await click(tester, find.textContaining('Recarga Telcel 100 ·').last);
      await tester.enterText(find.byType(TextFormField).last, '5512345678');
      await click(tester, find.text('Revisar compra'));
      await click(tester, find.text('Confirmar pago'));
      expect(find.text('Ingresa los seis dígitos del PIN.'), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, '123456');
      await click(tester, find.text('Confirmar pago'));
      expect(find.text('El PIN es incorrecto.'), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, '123456');
      await click(tester, find.text('Confirmar pago'));
      expect(find.text('Pago pendiente'), findsOneWidget);
      await click(tester, find.text('Consultar estado'));
      expect(find.text('Pago exitoso'), findsOneWidget);
      await click(tester, find.text('Volver al catálogo'));
      await click(tester, find.text('Historial').last);
      expect(find.text('Pago fallido'), findsOneWidget);
      expect(find.text('Pago pendiente'), findsOneWidget);
      await click(tester, find.text('Ver detalle').first);
      expect(find.text('•••• 0724'), findsOneWidget);
      await click(tester, find.text('Volver al historial'));
      await click(tester, find.text('Mis cuentas').last);
      expect(find.text('Cuenta •••• 0724'), findsWidgets);
      expect(find.textContaining('Desactivar'), findsNothing);
      await click(tester, find.text('Cuenta •••• 0186'));
      expect(
        find.text('Esta cuenta no está disponible para realizar pagos.'),
        findsOneWidget,
      );
      await click(tester, find.text('Cerrar sesión'));
      expect(find.text('Bienvenido'), findsOneWidget);
      expect(
        client.requests.where((path) => path == 'cuentas/desactivar'),
        isEmpty,
      );
      expect(client.requests.where((path) => path == 'pagos'), hasLength(2));
      expect(tester.takeException(), isNull);
    },
    skip: !kIsWeb,
  );

  testWidgets('web conserva los siete pasos y valida antes de registrar', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final client = AppFixtureClient();
    await tester.pumpWidget(fixtureApp(client));
    await click(tester, find.text('Regístrate'));
    await click(tester, find.text('Continuar'));
    expect(client.requests.where((path) => path == 'clientes'), isEmpty);
    final form = tester
        .widget<RegistrationTextField>(find.byType(RegistrationTextField).first)
        .form;
    seedRegistrationForm(form);
    for (var i = 0; i < 6; i++) {
      if (find.text('Verificar correo').evaluate().isNotEmpty) {
        await click(tester, find.text('Verificar correo'));
        await tester.enterText(
          find.descendant(
            of: find.byType(Dialog),
            matching: find.byType(TextField),
          ),
          '123456',
        );
        await tester.pumpAndSettle();
      }
      await click(tester, find.text('Continuar'));
    }
    expect(find.text('Revisa tus datos'), findsOneWidget);
    await click(tester, find.text('Crear mi cuenta'));
    expect(find.text('Registro completado'), findsOneWidget);
    expect(find.text('•••• 0724'), findsOneWidget);
    expect(client.requests.where((path) => path == 'clientes'), hasLength(1));
    await click(tester, find.text('Iniciar sesión'));
    expect(find.text('Bienvenido'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, skip: !kIsWeb);
}
