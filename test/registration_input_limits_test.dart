import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gesto_pago_app/app/desktop/desktop_theme.dart';
import 'package:gesto_pago_app/app/theme.dart';
import 'package:gesto_pago_app/features/registration/domain/validation/registration_input_rules.dart';
import 'package:gesto_pago_app/features/registration/presentation/controllers/registration_form_controller.dart';
import 'package:gesto_pago_app/features/registration/presentation/steps/security_step.dart';
import 'package:gesto_pago_app/features/registration/presentation/widgets/registration_fields.dart';

TextEditingValue edit(String text) => TextEditingValue(
  text: text,
  selection: TextSelection.collapsed(offset: text.length),
);

void main() {
  test(
    'respeta el máximo de todos los campos sin modificar el valor al excederlo',
    () {
      final form = RegistrationFormController();
      addTearDown(form.dispose);
      for (final field in RegistrationField.values) {
        if (field.catalog ||
            field == RegistrationField.birthDate ||
            field == RegistrationField.monthlyIncome) {
          continue;
        }
        final text = List.filled(
          field.maxLength,
          field.digitsOnly ? '1' : 'A',
        ).join();
        final extra = field.digitsOnly ? '1' : 'A';
        final formatter = form.inputFormatter(field);
        final accepted = formatter.formatEditUpdate(
          TextEditingValue.empty,
          edit(text),
        );
        expect(accepted.text, text, reason: field.name);
        expect(
          formatter.formatEditUpdate(accepted, edit('$text$extra')).text,
          text,
          reason: field.name,
        );
        expect(form.error(field), isNull, reason: field.name);
        expect(
          RegistrationInputRules.error(field, '$text$extra'),
          isNotNull,
          reason: field.name,
        );
        final corrected = text.substring(0, text.length - 1);
        expect(
          formatter.formatEditUpdate(accepted, edit(corrected)).text,
          corrected,
        );
        expect(form.error(field), isNull, reason: field.name);
      }
    },
  );

  test(
    'teléfonos, código postal y PIN rechazan letras, espacios y símbolos',
    () {
      final form = RegistrationFormController();
      addTearDown(form.dispose);
      for (final field in RegistrationField.values.where(
        (field) => field.digitsOnly,
      )) {
        final formatter = form.inputFormatter(field);
        final value = formatter.formatEditUpdate(
          TextEditingValue.empty,
          edit('123'),
        );
        for (final invalid in ['123a', '123#', '123 ', '+123', '１２３']) {
          expect(
            formatter.formatEditUpdate(value, edit(invalid)).text,
            '123',
            reason: field.name,
          );
          expect(form.error(field), 'Solo admite números.');
        }
      }
    },
  );

  test('nombres conservan acentos y rechazan números o símbolos', () {
    final form = RegistrationFormController();
    addTearDown(form.dispose);
    final formatter = form.inputFormatter(RegistrationField.name);
    final accepted = formatter.formatEditUpdate(
      TextEditingValue.empty,
      edit('Ángela Ñandú'),
    );
    expect(accepted.text, 'Ángela Ñandú');
    expect(
      formatter.formatEditUpdate(accepted, edit('Ángela1')).text,
      accepted.text,
    );
    expect(
      form.error(RegistrationField.name),
      'Solo admite letras y espacios.',
    );
    expect(
      formatter.formatEditUpdate(accepted, edit('Ángela@')).text,
      accepted.text,
    );
  });

  test('CURP y RFC se convierten a mayúsculas y respetan sus caracteres', () {
    final form = RegistrationFormController();
    addTearDown(form.dispose);
    final curp = form.inputFormatter(RegistrationField.curp);
    final rfc = form.inputFormatter(RegistrationField.rfc);
    expect(
      curp
          .formatEditUpdate(TextEditingValue.empty, edit('lohm981115mdfprr01'))
          .text,
      'LOHM981115MDFPRR01',
    );
    expect(
      curp.formatEditUpdate(TextEditingValue.empty, edit('LOHM@')).text,
      isEmpty,
    );
    expect(
      rfc.formatEditUpdate(TextEditingValue.empty, edit('ñ&aa981115ab1')).text,
      'Ñ&AA981115AB1',
    );
    expect(
      rfc.formatEditUpdate(TextEditingValue.empty, edit('RFC@')).text,
      isEmpty,
    );
  });

  test('números exterior e interior conservan letras y signos admitidos por la API', () {
    for (final field in [
      RegistrationField.exteriorNumber,
      RegistrationField.interiorNumber,
    ]) {
      for (final value in ['12A', 'S/N', '4-B']) {
        expect(RegistrationInputRules.error(field, value), isNull);
      }
      expect(field.maxLength, 20);
    }
  });

  test(
    'importe admite hasta 13 enteros y dos decimales sin notación exponencial',
    () {
      final form = RegistrationFormController();
      addTearDown(form.dispose);
      final formatter = form.inputFormatter(RegistrationField.monthlyIncome);
      for (final value in ['1', '1.', '1,', '1.01', '9999999999999.99']) {
        expect(
          formatter.formatEditUpdate(TextEditingValue.empty, edit(value)).text,
          value,
        );
      }
      for (final value in [
        '1.001',
        '1,1,1',
        '10000000000000',
        '1e3',
        '-1',
        'NaN',
      ]) {
        expect(
          formatter.formatEditUpdate(TextEditingValue.empty, edit(value)).text,
          isEmpty,
        );
        expect(
          form.error(RegistrationField.monthlyIncome),
          RegExp(r'^[0-9]*(?:[.,][0-9]*)?$').hasMatch(value)
              ? isNull
              : isNotNull,
        );
        expect(
          RegistrationInputRules.error(RegistrationField.monthlyIncome, value),
          isNotNull,
        );
      }
    },
  );

  test('contraseña y confirmación respetan el límite con Unicode sin recortar secretos', () {
    final form = RegistrationFormController();
    addTearDown(form.dispose);
    final boundary = '${'Á' * 34}ab1!';
    expect(boundary, hasLength(38));
    for (final field in [
      RegistrationField.password,
      RegistrationField.passwordConfirmation,
    ]) {
      final formatter = form.inputFormatter(field);
      final accepted = formatter.formatEditUpdate(
        TextEditingValue.empty,
        edit(boundary),
      );
      expect(accepted.text, boundary);
      expect(
        formatter.formatEditUpdate(accepted, edit('${boundary}a')).text,
        boundary,
      );
      expect(form.error(field), isNull);
      expect(
        RegistrationInputRules.error(field, '${boundary}a'),
        contains('tamaño permitido'),
      );
      expect(
        formatter.formatEditUpdate(accepted, edit(' Abcd1! ')).text,
        ' Abcd1! ',
      );
    }
  });

  test('respeta composición del teclado y restaura el último valor válido al finalizar', () {
    final form = RegistrationFormController();
    addTearDown(form.dispose);
    final formatter = form.inputFormatter(RegistrationField.name);
    final start = edit('Ana');
    final composing = TextEditingValue(
      text: 'Ana1',
      selection: const TextSelection.collapsed(offset: 4),
      composing: const TextRange(start: 3, end: 4),
    );
    expect(formatter.formatEditUpdate(start, composing), composing);
    expect(formatter.formatEditUpdate(composing, edit('Ana1')).text, 'Ana');
    expect(
      form.error(RegistrationField.name),
      'Solo admite letras y espacios.',
    );
  });

  for (final width in [320.0, 1440.0]) {
    testWidgets(
      'limita el teléfono, muestra el motivo y conserva su valor en ancho $width',
      (tester) async {
        tester.view.physicalSize = Size(width, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final form = RegistrationFormController();
        addTearDown(form.dispose);
        await tester.pumpWidget(
          MaterialApp(
            theme: width > 700 ? desktopTheme() : gestoPagoTheme(),
            home: Scaffold(
              body: ListenableBuilder(
                listenable: form,
                builder: (_, _) => RegistrationTextField(
                  form: form,
                  field: RegistrationField.mobilePhone,
                  label: 'Teléfono móvil',
                ),
              ),
            ),
          ),
        );
        final input = find.byType(TextField);
        await tester.enterText(input, '5512345678');
        await tester.enterText(input, '55123456789');
        await tester.pumpAndSettle();
        expect(form.text(RegistrationField.mobilePhone), '5512345678');
        expect(find.text('Admite como máximo 10 dígitos.'), findsNothing);
        await tester.enterText(input, '551234567a');
        await tester.pumpAndSettle();
        expect(form.text(RegistrationField.mobilePhone), '5512345678');
        expect(find.text('Solo admite números.'), findsOneWidget);
        await tester.enterText(input, '551234567');
        await tester.pumpAndSettle();
        expect(find.text('Solo admite números.'), findsNothing);
        await tester.testTextInput.receiveAction(TextInputAction.next);
        form.focusNode(RegistrationField.mobilePhone).unfocus();
        await tester.pumpAndSettle();
        expect(find.text('Ingresa exactamente 10 dígitos.'), findsOneWidget);
        expect(
          tester
              .getSize(find.byKey(form.key(RegistrationField.mobilePhone)))
              .width,
          closeTo(width, 1),
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  testWidgets(
    'PIN de registro usa el límite y muestra errores sin modificar otros códigos',
    (tester) async {
      final form = RegistrationFormController();
      addTearDown(form.dispose);
      await tester.pumpWidget(
        MaterialApp(
          theme: gestoPagoTheme(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: ListenableBuilder(
                listenable: form,
                builder: (_, _) => SecurityStep(form: form),
              ),
            ),
          ),
        ),
      );
      final pin = find.descendant(
        of: find.byKey(form.key(RegistrationField.pin)),
        matching: find.byType(TextField),
      );
      await tester.ensureVisible(pin);
      await tester.enterText(pin, '012345');
      await tester.enterText(pin, '0123456');
      await tester.pumpAndSettle();
      expect(form.text(RegistrationField.pin), '012345');
      expect(find.text('Admite como máximo 6 dígitos.'), findsNothing);
      await tester.enterText(pin, '01234x');
      await tester.pumpAndSettle();
      expect(find.text('Solo admite números.'), findsOneWidget);
      expect(form.text(RegistrationField.pin), '012345');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
