import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gesto_pago_app/app/desktop/desktop_theme.dart';
import 'package:gesto_pago_app/app/theme.dart';
import 'package:gesto_pago_app/features/registration/domain/validation/password_assessment.dart';
import 'package:gesto_pago_app/features/registration/domain/validation/registration_validator.dart';
import 'package:gesto_pago_app/features/registration/presentation/controllers/registration_form_controller.dart';
import 'package:gesto_pago_app/features/registration/presentation/steps/security_step.dart';
import 'package:gesto_pago_app/features/registration/presentation/widgets/registration_password_strength.dart';

void main() {
  test(
    'indicador y validador coinciden con longitud permitida y cada requisito',
    () {
      final validator = RegistrationValidator();
      for (final value in [
        '',
        'Abcd1!A',
        'Abcd12!A',
        'Abcde12!A',
        'abcd12!a',
        'ABCD12!A',
        'Abcdef!A',
        'Abcde12A',
        'Ábcd12!A',
        ' Abcd1! ',
        'Abcd1!A\n',
        'Abcd1!A\u0085',
        'Abcd1!A\u2028',
        'Abcd1!A\u2029',
      ]) {
        final assessment = PasswordAssessment(value);
        final expected = ['Abcd12!A', 'Ábcd12!A', ' Abcd1! '].contains(value);
        expect(assessment.isValid, expected, reason: value);
        expect(assessment.error == null, expected, reason: value);
        expect(assessment.progress == 1, expected, reason: value);
        expect(
          validator.validate(RegistrationField.password, {
                RegistrationField.password: value,
              }) ==
              null,
          expected,
          reason: value,
        );
      }
      final empty = PasswordAssessment('');
      expect(empty.progress, 0);
      expect(empty.completed, 0);
      expect(
        PasswordAssessment('abcd12!a')
            .requirements[PasswordRequirement.uppercase],
        isFalse,
      );
      expect(
        PasswordAssessment('ABCD12!A')
            .requirements[PasswordRequirement.lowercase],
        isFalse,
      );
      expect(
        PasswordAssessment('Abcdef!A').requirements[PasswordRequirement.number],
        isFalse,
      );
      expect(
        PasswordAssessment('Abcde12A').requirements[PasswordRequirement.symbol],
        isFalse,
      );
      expect(
        PasswordAssessment('Abcd1!A').requirements[PasswordRequirement.length],
        isFalse,
      );
      expect(
        PasswordAssessment('${'A' * 65}a1!')
            .requirements[PasswordRequirement.length],
        isFalse,
      );
    },
  );

  for (final width in [320.0, 1440.0]) {
    for (final scale in [1.0, 1.6]) {
      testWidgets(
        'requisitos en vivo, límite y confirmación: $width / $scale',
        (tester) async {
          tester.view.physicalSize = Size(width, 900);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final form = RegistrationFormController();
          addTearDown(form.dispose);
          await tester.pumpWidget(
            MaterialApp(
              theme: width > 700 ? desktopTheme() : gestoPagoTheme(),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(scale),
                  disableAnimations: scale > 1,
                ),
                child: child!,
              ),
              home: Scaffold(
                body: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: ListenableBuilder(
                      listenable: form,
                      builder: (context, _) => SecurityStep(form: form),
                    ),
                  ),
                ),
              ),
            ),
          );
          final password = find.descendant(
            of: find.byKey(form.key(RegistrationField.password)),
            matching: find.byType(EditableText),
          );
          final confirmation = find.descendant(
            of: find.byKey(form.key(RegistrationField.passwordConfirmation)),
            matching: find.byType(EditableText),
          );
          expect(find.byType(RegistrationPasswordStrength), findsOneWidget);
          expect(find.text('Sin contraseña'), findsOneWidget);
          expect(tester.widget<EditableText>(password).obscureText, isTrue);
          for (final (text, label, progress, error) in [
            ('Abc', 'Débil', .4, 'Usa exactamente 8 caracteres.'),
            (
              'Abcdef12',
              'Media',
              .8,
              'Incluye mayúscula, minúscula, número y símbolo.',
            ),
            ('Abcd12!A', 'Segura', 1.0, null),
            ('Abcd12!A9', 'Segura', 1.0, null),
            ('Abcd12!', 'Media', .8, 'Usa exactamente 8 caracteres.'),
            ('', 'Sin contraseña', .0, 'Este campo es obligatorio.'),
          ]) {
            await tester.enterText(password, text);
            await tester.pumpAndSettle();
            expect(find.text(label), findsOneWidget);
            expect(
              tester
                  .widget<LinearProgressIndicator>(
                    find.byType(LinearProgressIndicator),
                  )
                  .value,
              closeTo(progress, .001),
            );
            expect(
              form[RegistrationField.password].text.length,
              lessThanOrEqualTo(8),
            );
            expect(form.error(RegistrationField.password), error);
            if (error != null) expect(find.text(error), findsOneWidget);
            expect(tester.takeException(), isNull);
          }
          await tester.enterText(password, 'Abcd12!A');
          await tester.pumpAndSettle();
          final semantics = tester.ensureSemantics();
          expect(
            find.bySemanticsLabel('Cumplido: Exactamente 8 caracteres'),
            findsOneWidget,
          );
          expect(
            find.bySemanticsLabel('Cumplido: Un carácter especial'),
            findsOneWidget,
          );
          semantics.dispose();
          await tester.ensureVisible(confirmation);
          await tester.enterText(confirmation, 'Abcd12!A');
          await tester.pumpAndSettle();
          expect(
            form.validate([
              RegistrationField.password,
              RegistrationField.passwordConfirmation,
            ]),
            isTrue,
          );
          await tester.enterText(confirmation, 'Abcd12!A9');
          await tester.pumpAndSettle();
          expect(form[RegistrationField.passwordConfirmation].text, 'Abcd12!A');
          await tester.ensureVisible(password);
          await tester.enterText(password, 'Abcd12!B');
          await tester.pumpAndSettle();
          expect(
            form.error(RegistrationField.passwordConfirmation),
            'Las contraseñas no coinciden.',
          );
          await tester.pumpWidget(const SizedBox.shrink());
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
