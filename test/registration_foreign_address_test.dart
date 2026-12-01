import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gesto_pago_app/app/theme.dart';
import 'package:gesto_pago_app/features/registration/data/registration_catalog_repository.dart';
import 'package:gesto_pago_app/features/registration/data/registration_postal_repository.dart';
import 'package:gesto_pago_app/features/registration/domain/models/registration_catalog_option.dart';
import 'package:gesto_pago_app/features/registration/presentation/controllers/registration_address_controller.dart';
import 'package:gesto_pago_app/features/registration/presentation/controllers/registration_form_controller.dart';
import 'package:gesto_pago_app/features/registration/presentation/steps/address_step.dart';
import 'package:gesto_pago_app/features/registration/presentation/widgets/registration_fields.dart';

import 'support/registration_catalog_fixtures.dart';

class AddressClient extends RegistrationCatalogFixtureClient {
  Completer<Map<String, dynamic>>? pending;
  @override
  Future<Map<String, dynamic>> getPublic(String path) {
    if (path.startsWith('catalogos/codigos-postales/') && pending != null) {
      requests.add(path);
      return pending!.future;
    }
    return super.getPublic(path);
  }
}

final mexico = RegistrationCatalogOption(id: 'MX', name: 'México');
final usa = RegistrationCatalogOption(id: 'US', name: 'Estados Unidos');
final addressFields = [
  RegistrationField.country,
  RegistrationField.postalCode,
  RegistrationField.state,
  RegistrationField.municipality,
  RegistrationField.neighborhood,
  RegistrationField.street,
  RegistrationField.exteriorNumber,
];

Finder input(RegistrationField field) => find.descendant(
  of: find.byWidgetPredicate(
    (w) => w is RegistrationTextField && w.field == field,
  ),
  matching: find.byType(TextField),
);

void main() {
  testWidgets(
    'carga todos los países y no consulta códigos mexicanos para un domicilio extranjero',
    (tester) async {
      final client = AddressClient();
      final form = RegistrationFormController();
      final model = RegistrationAddressController(
        RegistrationPostalRepository(client),
        form,
        catalogs: RegistrationCatalogRepository(client),
      );
      await tester.pump();
      expect(
        model.options(RegistrationField.country).map((e) => e.id),
        containsAll(['MX', 'US']),
      );
      await model.select(RegistrationField.country, usa);
      form[RegistrationField.postalCode].text = '10001';
      form[RegistrationField.state].text = 'New York 1';
      form[RegistrationField.municipality].text = 'New York';
      form[RegistrationField.neighborhood].text = 'District 9';
      form[RegistrationField.street].text = '5th Avenue';
      form[RegistrationField.exteriorNumber].text = '10A';
      await tester.pump(const Duration(seconds: 1));
      await model.refresh();
      expect(client.requests, ['catalogos/paises']);
      expect(form.validate(addressFields), isTrue);
      form[RegistrationField.postalCode].text = '10001-1234';
      expect(form.text(RegistrationField.state), 'New York 1');
      expect(form.validate(addressFields), isTrue);
      model.dispose();
      form.dispose();
    },
  );

  testWidgets(
    'cambiar de país descarta la consulta pendiente y borra solo los datos de ubicación',
    (tester) async {
      final client = AddressClient();
      final form = RegistrationFormController();
      final model = RegistrationAddressController(
        RegistrationPostalRepository(client),
        form,
        catalogs: RegistrationCatalogRepository(client),
      );
      await tester.pump();
      await model.select(RegistrationField.country, mexico);
      client.pending = Completer();
      form[RegistrationField.postalCode].text = '37800';
      await tester.pump(const Duration(milliseconds: 300));
      expect(model.busy, isTrue);
      await model.select(RegistrationField.country, usa);
      expect(model.busy, isFalse);
      expect(form.text(RegistrationField.postalCode), isEmpty);
      form[RegistrationField.state].text = 'New York';
      form[RegistrationField.municipality].text = 'City 2';
      form[RegistrationField.neighborhood].text = 'District 9';
      form[RegistrationField.street].text = '5th Avenue';
      client.pending!.complete(
        await RegistrationCatalogFixtureClient().getPublic(
          'catalogos/codigos-postales/37800',
        ),
      );
      await tester.pump();
      expect(form.text(RegistrationField.state), 'New York');
      expect(form.text(RegistrationField.neighborhood), 'District 9');
      expect(model.resolved, isFalse);
      await model.select(RegistrationField.country, mexico);
      expect(form.text(RegistrationField.state), isEmpty);
      expect(form.text(RegistrationField.municipality), isEmpty);
      expect(form.text(RegistrationField.neighborhood), isEmpty);
      expect(form.text(RegistrationField.street), '5th Avenue');
      model.dispose();
      form.dispose();
    },
  );

  for (final width in [320.0, 1280.0]) {
    testWidgets(
      'captura manual con letras y números y formato postal extranjero: $width',
      (tester) async {
        tester.view.physicalSize = Size(width, 1100);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final client = AddressClient();
        final form = RegistrationFormController();
        final model = RegistrationAddressController(
          RegistrationPostalRepository(client),
          form,
          catalogs: RegistrationCatalogRepository(client),
        );
        await tester.pumpWidget(
          MaterialApp(
            theme: gestoPagoTheme(),
            home: Scaffold(
              body: SingleChildScrollView(
                child: ListenableBuilder(
                  listenable: Listenable.merge([form, model]),
                  builder: (context, child) => Padding(
                    padding: const EdgeInsets.all(16),
                    child: AddressStep(form: form, address: model),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await model.select(RegistrationField.country, usa);
        await tester.pumpAndSettle();
        for (final entry in {
          RegistrationField.state: 'State 1',
          RegistrationField.municipality: 'City 2',
          RegistrationField.neighborhood: 'District 9',
          RegistrationField.street: '5th Avenue',
          RegistrationField.exteriorNumber: '10A',
          RegistrationField.postalCode: 'SW1A 1AA',
        }.entries) {
          await tester.ensureVisible(input(entry.key));
          await tester.enterText(input(entry.key), entry.value);
          await tester.pump();
        }
        expect(form.validate(addressFields), isTrue);
        await tester.ensureVisible(input(RegistrationField.state));
        await tester.enterText(input(RegistrationField.state), 'State@1');
        await tester.pumpAndSettle();
        expect(form.text(RegistrationField.state), 'State 1');
        expect(
          find.text('Solo admite letras, números y espacios.'),
          findsOneWidget,
        );
        await tester.enterText(input(RegistrationField.state), 'State 3');
        await tester.pumpAndSettle();
        expect(
          find.text('Solo admite letras, números y espacios.'),
          findsNothing,
        );
        await tester.ensureVisible(input(RegistrationField.postalCode));
        await tester.enterText(input(RegistrationField.postalCode), 'A' * 20);
        await tester.enterText(input(RegistrationField.postalCode), 'A' * 21);
        expect(form.text(RegistrationField.postalCode), 'A' * 20);
        expect(
          client.requests.where((p) => p.contains('codigos-postales')),
          isEmpty,
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        model.dispose();
        form.dispose();
      },
    );
  }
}
