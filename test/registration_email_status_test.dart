import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gesto_pago_app/app/theme.dart';
import 'package:gesto_pago_app/core/ui/app_widgets.dart';
import 'package:gesto_pago_app/features/registration/presentation/controllers/registration_email_controller.dart';
import 'package:gesto_pago_app/features/registration/presentation/controllers/registration_form_controller.dart';
import 'package:gesto_pago_app/features/registration/presentation/steps/contact_step.dart';

import 'registration_email_test.dart' as fixtures;

void main() {
  for (final width in [320.0, 1280.0]) {
    testWidgets(
      'correo validado en verde y pierde la validación al editarlo: $width',
      (tester) async {
        tester.view.physicalSize = Size(width, 850);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final form = RegistrationFormController();
        form[RegistrationField.email].text = 'persona@gmail.com';
        final model = RegistrationEmailController(
          fixtures.EmailRepository(),
          form[RegistrationField.email],
          onVerified: (id) => form.emailVerificationId = id,
        );
        await tester.pumpWidget(
          MaterialApp(
            theme: gestoPagoTheme(),
            home: Scaffold(
              body: SingleChildScrollView(
                child: ListenableBuilder(
                  listenable: Listenable.merge([form, model]),
                  builder: (context, child) => Padding(
                    padding: const EdgeInsets.all(24),
                    child: ContactStep(
                      form: form,
                      emailVerification: model,
                      onVerifyEmail: () {},
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        expect(find.text('Correo validado'), findsNothing);
        await model.send();
        await model.confirm('012345');
        await tester.pumpAndSettle();
        expect(find.text('Correo validado'), findsOneWidget);
        expect(find.byType(FieldSuccess), findsOneWidget);
        expect(find.text('Verificar correo'), findsNothing);
        final email = tester.widget<TextField>(find.byType(TextField).first);
        expect(email.decoration!.enabledBorder!.borderSide.color, success);
        expect(email.decoration!.focusedBorder!.borderSide.color, success);
        form.applyServerErrors({RegistrationField.email: 'Revisa tu correo.'});
        await tester.pumpAndSettle();
        expect(find.text('Correo validado'), findsNothing);
        expect(find.byType(FieldError), findsOneWidget);
        await tester.enterText(find.byType(TextField).first, 'otra@gmail.com');
        await tester.pumpAndSettle();
        expect(model.verified, isFalse);
        expect(form.emailVerificationId, isNull);
        expect(find.text('Correo validado'), findsNothing);
        expect(find.text('Verificar correo'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        model.dispose();
        form.dispose();
      },
    );
  }
}
