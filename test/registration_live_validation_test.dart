import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gesto_pago_app/app/desktop/desktop_theme.dart';
import 'package:gesto_pago_app/app/theme.dart';
import 'package:gesto_pago_app/features/registration/presentation/controllers/registration_form_controller.dart';
import 'package:gesto_pago_app/features/registration/presentation/widgets/registration_fields.dart';

void main() {
  for (final desktop in [false, true]) {
    testWidgets(
      'valida al escribir, corregir y borrar sin salir del campo: desktop=$desktop',
      (tester) async {
        final form = RegistrationFormController();
        await tester.pumpWidget(
          MaterialApp(
            theme: desktop ? desktopTheme() : gestoPagoTheme(),
            home: Scaffold(
              body: ListenableBuilder(
                listenable: form,
                builder: (_, _) => RegistrationTextField(
                  form: form,
                  field: RegistrationField.name,
                  label: 'Nombre',
                  inlineLabel: true,
                ),
              ),
            ),
          ),
        );
        expect(find.text('Este campo es obligatorio.'), findsNothing);
        await tester.enterText(find.byType(TextField), 'A');
        await tester.pumpAndSettle();
        expect(form.focusNode(RegistrationField.name).hasFocus, isTrue);
        expect(find.text('Ingresa entre 2 y 50 caracteres.'), findsOneWidget);
        await tester.enterText(find.byType(TextField), 'Al');
        await tester.pumpAndSettle();
        expect(find.text('Ingresa entre 2 y 50 caracteres.'), findsNothing);
        await tester.enterText(find.byType(TextField), 'Al1');
        await tester.pumpAndSettle();
        expect(find.text('Solo admite letras y espacios.'), findsOneWidget);
        await tester.enterText(find.byType(TextField), 'A' * 50);
        await tester.pumpAndSettle();
        expect(form.error(RegistrationField.name), isNull);
        await tester.enterText(find.byType(TextField), 'A' * 51);
        await tester.pumpAndSettle();
        expect(form.text(RegistrationField.name).length, 50);
        expect(form.error(RegistrationField.name), isNull);
        await tester.enterText(find.byType(TextField), '');
        await tester.pumpAndSettle();
        expect(find.text('Este campo es obligatorio.'), findsOneWidget);
        expect(form.focusNode(RegistrationField.name).hasFocus, isTrue);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        form.dispose();
      },
    );
  }

  test('valida correo y teléfono desde la primera edición y conserva opcionales vacíos', () {
    final form = RegistrationFormController();
    addTearDown(form.dispose);
    form[RegistrationField.email].text = 'cliente';
    expect(form.error(RegistrationField.email), isNotNull);
    form[RegistrationField.email].text = 'cliente@gmail.com';
    expect(form.error(RegistrationField.email), isNull);
    form[RegistrationField.mobilePhone].text = '55';
    expect(form.error(RegistrationField.mobilePhone), isNotNull);
    form[RegistrationField.mobilePhone].text = '5512345678';
    expect(form.error(RegistrationField.mobilePhone), isNull);
    form[RegistrationField.middleName].text = 'A';
    expect(form.error(RegistrationField.middleName), isNotNull);
    form[RegistrationField.middleName].clear();
    expect(form.error(RegistrationField.middleName), isNull);
  });
}
