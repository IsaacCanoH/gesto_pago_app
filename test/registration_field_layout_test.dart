import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gesto_pago_app/app/desktop/desktop_theme.dart';
import 'package:gesto_pago_app/app/theme.dart';
import 'package:gesto_pago_app/features/registration/domain/models/registration_catalog_option.dart';
import 'package:gesto_pago_app/features/registration/presentation/controllers/registration_form_controller.dart';
import 'package:gesto_pago_app/features/registration/presentation/widgets/registration_fields.dart';

void main() {
  testWidgets(
    'restaura el ancho disponible excepto para números exterior e interior',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final field in RegistrationField.values) {
        final key = UniqueKey();
        await tester.pumpWidget(
          MaterialApp(
            theme: gestoPagoTheme(),
            home: Scaffold(
              body: SizedBox(
                width: 960,
                child: RegistrationFieldWidth(
                  field: field,
                  child: SizedBox(key: key, width: double.infinity, height: 60),
                ),
              ),
            ),
          ),
        );
        final expected = switch (field) {
          RegistrationField.exteriorNumber => 160.0,
          RegistrationField.interiorNumber => 220.0,
          _ => 960.0,
        };
        expect(
          tester.getSize(find.byKey(key)).width,
          closeTo(expected, 1),
          reason: field.name,
        );
      }
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
  for (final width in [320.0, 1200.0]) {
    for (final scale in [1.0, 1.6]) {
      testWidgets(
        'números completos y flecha centrada en ancho $width y escala $scale',
        (tester) async {
          tester.view.physicalSize = Size(width, 800);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final form = RegistrationFormController();
          addTearDown(form.dispose);
          form.selectCatalog(
            RegistrationField.country,
            RegistrationCatalogOption(id: 'MX', name: 'México'),
          );
          await tester.pumpWidget(
            MaterialApp(
              theme: width > 700 ? desktopTheme() : gestoPagoTheme(),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: Scaffold(
                body: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: ListenableBuilder(
                      listenable: form,
                      builder: (context, _) => Column(
                        children: [
                          RegistrationTextField(
                            form: form,
                            field: RegistrationField.country,
                            label: 'País',
                            inlineLabel: true,
                            readOnly: true,
                            maxLines: 3,
                            suffix: IconButton(
                              onPressed: () {},
                              icon: const Icon(
                                Icons.keyboard_arrow_down_rounded,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          RegistrationFieldPair(
                            firstFlex: 4,
                            secondFlex: 6,
                            first: RegistrationTextField(
                              form: form,
                              field: RegistrationField.exteriorNumber,
                              label: 'Número exterior',
                              hint: 'Núm.',
                              inlineLabel: true,
                            ),
                            second: RegistrationTextField(
                              form: form,
                              field: RegistrationField.interiorNumber,
                              label: 'Número interior (opcional)',
                              hint: 'Núm.',
                              inlineLabel: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final country = find.byKey(form.key(RegistrationField.country));
          final input = find.descendant(
            of: country,
            matching: find.byType(EditableText),
          );
          final arrow = find.descendant(
            of: country,
            matching: find.byType(Icon),
          );
          expect(
            tester.getCenter(input).dy,
            closeTo(tester.getCenter(arrow).dy, 1),
          );
          if (scale == 1) expect(tester.getSize(country).height, lessThan(85));
          for (final field in [
            RegistrationField.exteriorNumber,
            RegistrationField.interiorNumber,
          ]) {
            final container = find.byKey(form.key(field));
            final input = find.descendant(
              of: container,
              matching: find.byType(TextField),
            );
            await tester.ensureVisible(input);
            await tester.enterText(
              input,
              field == RegistrationField.exteriorNumber ? '123' : '4B',
            );
            await tester.pumpAndSettle();
            final content = tester.getRect(
              find.descendant(
                of: container,
                matching: find.byType(EditableText),
              ),
            );
            final bounds = tester.getRect(container);
            final maxWidth = field == RegistrationField.exteriorNumber
                ? 160
                : 220;
            expect(bounds.width, lessThanOrEqualTo(maxWidth * scale));
            expect(bounds.top, lessThan(content.top));
            expect(bounds.bottom, greaterThanOrEqualTo(content.bottom));
            expect(tester.takeException(), isNull);
          }
          form.applyServerErrors({
            RegistrationField.exteriorNumber: 'Revisa el número exterior.',
          });
          await tester.pumpAndSettle();
          expect(find.text('Revisa el número exterior.'), findsOneWidget);
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox.shrink());
        },
      );
    }
  }
}
