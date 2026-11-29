import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gesto_pago_app/core/ui/service_image.dart';
import 'package:gesto_pago_app/features/catalog/data/models/product.dart';

import 'app_fixtures.dart';

Future<void> runMobileFlow(
  WidgetTester tester, {
  Future<void> Function(String)? capture,
}) async {
  await tester.binding.setSurfaceSize(const Size(393, 852));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final client = AppFixtureClient(enroll: true);
  Future<void> waitFor(Finder finder) async {
    for (
      var attempt = 0;
      attempt < 100 && finder.evaluate().isEmpty;
      attempt++
    ) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(finder, findsWidgets);
  }

  Future<void> tap(Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  await tester.pumpWidget(fixtureApp(client));
  await capture?.call('mobile-login');
  await tester.enterText(
    find.byType(TextFormField).at(0),
    'cliente@example.com',
  );
  await tester.enterText(find.byType(TextFormField).at(1), 'ClaveSegura1!');
  await tap(find.text('Iniciar sesión'));
  expect(find.text('Configura tu autenticador'), findsOneWidget);
  expect(find.text('O'), findsOneWidget);
  await capture?.call('mobile-authenticator-qr');
  await tester.ensureVisible(find.text('Copiar clave'));
  await capture?.call('mobile-authenticator-key');
  await tester.enterText(find.byType(TextField).last, '123456');
  await tester.pumpAndSettle();
  expect(find.text('Recargas y pagos de servicios'), findsOneWidget);
  expect(find.text('Bienvenid@, Mariana López Cruz'), findsOneWidget);
  expect(
    client.requests.where((path) => path == 'auth/totp/login'),
    hasLength(1),
  );
  expect(client.requests.where((path) => path == 'auth/2fa/reenviar'), isEmpty);
  await tester.enterText(find.byType(TextField).first, 'Telcel');
  await tester.pumpAndSettle();
  expect(tester.widget<ServiceImage>(find.byType(ServiceImage)).serviceId, 133);
  await capture?.call('mobile-catalog');
  await tap(find.widgetWithText(ListTile, 'Telcel'));
  await tap(find.byType(DropdownButtonFormField<ProductOffer>));
  await tap(find.textContaining('Recarga Telcel 100 ·').last);
  await capture?.call('mobile-service-detail');
  await tester.enterText(find.byType(TextFormField).last, '5512345678');
  await tap(find.text('Revisar compra'));
  expect(find.text('Cuenta •••• 0724'), findsOneWidget);
  await capture?.call('mobile-payment-review');
  await tester.enterText(find.byType(TextField).last, '123456');
  expect(client.requests.where((path) => path == 'pagos'), isEmpty);
  await tap(find.text('Confirmar pago'));
  expect(find.text('El PIN es incorrecto.'), findsOneWidget);
  await capture?.call('mobile-payment-validation');
  await tap(find.byType(TextField).last);
  await tester.enterText(find.byType(TextField).last, '123456');
  expect(
    tester.widget<TextField>(find.byType(TextField).last).controller!.text,
    '123456',
  );
  await tap(find.text('Confirmar pago'));
  await capture?.call('mobile-payment-retry');
  expect(client.requests.where((path) => path == 'pagos'), hasLength(2));
  await waitFor(find.text('Pago pendiente'));
  expect(find.text('Pago pendiente'), findsOneWidget);
  await capture?.call('mobile-payment-pending');
  await tap(find.text('Consultar estado'));
  await waitFor(find.text('Pago exitoso'));
  expect(find.text('Pago exitoso'), findsOneWidget);
  await capture?.call('mobile-payment-success');
  await tap(find.text('Volver al catálogo'));
  await tap(find.text('Historial').last);
  expect(find.text('Pago fallido'), findsOneWidget);
  await capture?.call('mobile-history');
  await tap(find.text('Recarga Telcel 100').first);
  expect(find.text('•••• 0724'), findsOneWidget);
  await capture?.call('mobile-receipt');
  await tap(find.text('Volver al historial'));
  await tap(find.text('Mis cuentas').last);
  expect(find.text('Cuenta •••• 0724'), findsOneWidget);
  expect(find.text('Cuenta •••• 0186'), findsOneWidget);
  expect(find.textContaining('Desactivar'), findsNothing);
  await capture?.call('mobile-accounts');
  expect(
    client.requests.where((path) => path == 'cuentas/desactivar'),
    isEmpty,
  );
  await tap(find.byTooltip('Cerrar sesión'));
  expect(find.text('Bienvenido'), findsOneWidget);
  expect(tester.takeException(), isNull);
}
