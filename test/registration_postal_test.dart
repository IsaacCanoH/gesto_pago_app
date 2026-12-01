import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gesto_pago_app/app/desktop/desktop_theme.dart';
import 'package:gesto_pago_app/app/theme.dart';
import 'package:gesto_pago_app/core/network/api_client.dart';
import 'package:gesto_pago_app/features/registration/data/registration_postal_repository.dart';
import 'package:gesto_pago_app/features/registration/data/registration_catalog_repository.dart';
import 'package:gesto_pago_app/features/registration/domain/models/registration_catalog_option.dart';
import 'package:gesto_pago_app/features/registration/presentation/controllers/registration_address_controller.dart';
import 'package:gesto_pago_app/features/registration/presentation/controllers/registration_form_controller.dart';
import 'package:gesto_pago_app/features/registration/presentation/steps/address_step.dart';

import 'support/registration_catalog_fixtures.dart';

class _Client extends RegistrationCatalogFixtureClient {
  Future<Map<String, dynamic>>? Function(String)? handler;
  @override
  Future<Map<String, dynamic>> getPublic(String path) {
    final pending = handler?.call(path);
    if (pending != null) {
      requests.add(path);
      return pending;
    }
    return super.getPublic(path);
  }
}

void main() {
  test('conserva ceros iniciales y reutiliza la consulta postal en curso y su resultado', () async {
    final client = _Client();
    final pending = Completer<Map<String, dynamic>>();
    client.handler = (_) => pending.future;
    final repository = RegistrationPostalRepository(client);
    final first = repository.lookup('06700');
    final second = repository.lookup('06700');
    pending.complete(
      await RegistrationCatalogFixtureClient().getPublic(
        'catalogos/codigos-postales/06700',
      ),
    );
    expect(await first, same(await second));
    expect(await repository.lookup('06700'), same(await first));
    expect(client.requests, ['catalogos/codigos-postales/06700']);
    expect((await first).postalCode, '06700');
  });

  test('rechaza respuestas incompletas y permite reintentar un fallo sin cachearlo', () async {
    final client = _Client();
    final repository = RegistrationPostalRepository(client);
    client.handler = (_) async => {
      'codigo': 0,
      'datos': {'codigoPostal': 'otro'},
    };
    await expectLater(repository.lookup('37800'), throwsA(isA<ApiException>()));
    client.handler = (_) =>
        Future.error(const ApiException('No disponible', statusCode: 503));
    await expectLater(repository.lookup('37800'), throwsA(isA<ApiException>()));
    client.handler = null;
    expect((await repository.lookup('37800')).state, 'Guanajuato');
    expect(client.requests, hasLength(3));
    await expectLater(
      repository.lookup('00000'),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 404)),
    );
  });

  testWidgets(
    'solo consulta al completar cinco dígitos y autocompleta una colonia única',
    (tester) async {
      final client = _Client();
      final form = RegistrationFormController();
      final address = RegistrationAddressController(
        RegistrationPostalRepository(client),
        form,
        catalogs: RegistrationCatalogRepository(client),
      );
      form.selectCatalog(
        RegistrationField.country,
        RegistrationCatalogOption(id: 'MX', name: 'México'),
      );
      form[RegistrationField.postalCode].text = '3780';
      await tester.pump(const Duration(seconds: 1));
      expect(client.requests, ['catalogos/paises']);
      form[RegistrationField.postalCode].text = '37800';
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      expect(client.requests, [
        'catalogos/paises',
        'catalogos/codigos-postales/37800',
      ]);
      expect(form.text(RegistrationField.country), 'México');
      expect(form.text(RegistrationField.state), 'Guanajuato');
      expect(
        form.text(RegistrationField.neighborhood),
        'Centro Dolores Hidalgo',
      );
      expect(address.resolved, isTrue);
      expect(
        form.validate([
          RegistrationField.state,
          RegistrationField.municipality,
          RegistrationField.neighborhood,
        ]),
        isTrue,
      );
      address.dispose();
      form.dispose();
    },
  );

  testWidgets(
    'descarta una respuesta tardía y limpia la dirección al cambiar el código',
    (tester) async {
      final client = _Client();
      final form = RegistrationFormController();
      final address = RegistrationAddressController(
        RegistrationPostalRepository(client),
        form,
        catalogs: RegistrationCatalogRepository(client),
      );
      form.selectCatalog(
        RegistrationField.country,
        RegistrationCatalogOption(id: 'MX', name: 'México'),
      );
      final first = Completer<Map<String, dynamic>>();
      client.handler = (path) => path.endsWith('37800') ? first.future : null;
      form[RegistrationField.postalCode].text = '37800';
      await tester.pump(const Duration(milliseconds: 300));
      form[RegistrationField.postalCode].text = '06700';
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      first.complete(
        await RegistrationCatalogFixtureClient().getPublic(
          'catalogos/codigos-postales/37800',
        ),
      );
      await tester.pump();
      expect(form.text(RegistrationField.state), 'Ciudad de México');
      expect(address.options(RegistrationField.neighborhood), hasLength(2));
      expect(form.text(RegistrationField.neighborhood), isEmpty);
      await address.select(
        RegistrationField.neighborhood,
        RegistrationCatalogOption(id: 'inventado', name: 'Otra colonia'),
      );
      expect(form.text(RegistrationField.neighborhood), isEmpty);
      await address.select(
        RegistrationField.neighborhood,
        address.options(RegistrationField.neighborhood).last,
      );
      expect(form.text(RegistrationField.neighborhood), 'Roma Norte');
      form[RegistrationField.postalCode].text = '0670';
      expect(form.text(RegistrationField.state), isEmpty);
      expect(form.text(RegistrationField.municipality), isEmpty);
      expect(form.text(RegistrationField.neighborhood), isEmpty);
      expect(address.resolved, isFalse);
      address.dispose();
      form.dispose();
    },
  );

  testWidgets(
    'permite reintentar y descarta errores y respuestas después de cerrar',
    (tester) async {
      final client = _Client();
      final form = RegistrationFormController();
      final address = RegistrationAddressController(
        RegistrationPostalRepository(client),
        form,
        catalogs: RegistrationCatalogRepository(client),
      );
      form.selectCatalog(
        RegistrationField.country,
        RegistrationCatalogOption(id: 'MX', name: 'México'),
      );
      client.handler = (_) => Future.error(const ApiException('Sin conexión'));
      form[RegistrationField.postalCode].text = '37800';
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      expect(address.lookupError, 'Sin conexión');
      client.handler = null;
      await address.refresh();
      expect(address.lookupError, isNull);
      expect(address.resolved, isTrue);
      final pending = Completer<Map<String, dynamic>>();
      client.handler = (_) => pending.future;
      form[RegistrationField.postalCode].text = '06700';
      await tester.pump(const Duration(milliseconds: 300));
      address.dispose();
      form.dispose();
      pending.completeError(const ApiException('Respuesta tardía'));
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );

  for (final width in [360.0, 1440.0]) {
    testWidgets(
      'dirección postal con lista anclada y campos alineados: $width',
      (tester) async {
        tester.view.physicalSize = Size(width, 1100);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final form = RegistrationFormController();
        final address = RegistrationAddressController(
          RegistrationPostalRepository(_Client()),
          form,
          catalogs: RegistrationCatalogRepository(_Client()),
        );
        await tester.pumpWidget(
          MaterialApp(
            theme: width > 700 ? desktopTheme() : gestoPagoTheme(),
            home: Scaffold(
              body: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: ListenableBuilder(
                    listenable: Listenable.merge([form, address]),
                    builder: (_, _) =>
                        AddressStep(form: form, address: address),
                  ),
                ),
              ),
            ),
          ),
        );
        final postal = find.descendant(
          of: find.byKey(form.key(RegistrationField.postalCode)),
          matching: find.byType(TextField),
        );
        form.selectCatalog(
          RegistrationField.country,
          RegistrationCatalogOption(id: 'MX', name: 'México'),
        );
        await tester.pumpAndSettle();
        await tester.enterText(postal, '06700');
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();
        expect(form.text(RegistrationField.state), 'Ciudad de México');
        await tester.ensureVisible(find.byTooltip('Seleccionar Colonia'));
        await tester.tap(find.byTooltip('Seleccionar Colonia'));
        await tester.pumpAndSettle();
        final search = find.byWidgetPredicate(
          (w) => w is TextField && w.decoration?.labelText == 'Buscar colonia',
        );
        expect(tester.widget<TextField>(search).focusNode!.hasFocus, isFalse);
        await tester.enterText(search, 'Roma');
        await tester.pumpAndSettle();
        await tester.tap(find.text('Roma Norte'));
        await tester.pumpAndSettle();
        expect(form.text(RegistrationField.neighborhood), 'Roma Norte');
        expect(find.byType(Dialog), findsNothing);
        expect(find.text('Ciudad'), findsNothing);
        expect(tester.takeException(), isNull);
        await address.select(
          RegistrationField.country,
          address
              .options(RegistrationField.country)
              .firstWhere((country) => country.id == 'MX'),
        );
        form[RegistrationField.birthDate].text = '15/11/1998';
        form[RegistrationField.monthlyIncome].text = '18000';
        final request =
            form.request.toJson()['domicilio'] as Map<String, Object>;
        expect(request['pais'], 'México');
        expect(request['codigoPostal'], '06700');
        expect(request['colonia'], 'Roma Norte');
        await tester.pumpWidget(const SizedBox.shrink());
        address.dispose();
        form.dispose();
      },
    );
  }
}
