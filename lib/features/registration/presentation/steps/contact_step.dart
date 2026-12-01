import 'package:flutter/material.dart';

import '../controllers/registration_form_controller.dart';
import '../controllers/registration_email_controller.dart';
import '../widgets/registration_fields.dart';

class ContactStep extends StatelessWidget {
  const ContactStep({
    super.key,
    required this.form,
    this.emailVerification,
    this.onVerifyEmail,
  });

  final RegistrationFormController form;
  final RegistrationEmailController? emailVerification;
  final VoidCallback? onVerifyEmail;

  @override
  Widget build(BuildContext context) => RegistrationFieldList(
    desktopGroups: const [
      [0],
      [1, 2],
    ],
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RegistrationTextField(
            form: form,
            field: RegistrationField.email,
            label: 'Correo electrónico',
            hint: 'tu.correo@gmail.com',
            keyboardType: TextInputType.emailAddress,
            icon: Icons.mail_outline_rounded,
            autofillHints: const [AutofillHints.email],
            errorMessage: emailVerification?.error,
            successMessage: emailVerification?.verified == true
                ? 'Correo validado'
                : null,
          ),
          if (emailVerification?.verified != true) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton(
                onPressed: emailVerification?.busy == true
                    ? null
                    : onVerifyEmail,
                child: Text(
                  emailVerification?.busy == true
                      ? 'Enviando código…'
                      : 'Verificar correo',
                ),
              ),
            ),
          ],
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RegistrationTextField(
            form: form,
            field: RegistrationField.mobilePhone,
            label: 'Teléfono móvil',
            hint: '10 dígitos',
            keyboardType: TextInputType.phone,
            icon: Icons.phone_outlined,
            autofillHints: const [AutofillHints.telephoneNumberNational],
          ),
          const RegistrationHelp('Ingresa el número sin espacios.'),
        ],
      ),
      RegistrationTextField(
        form: form,
        field: RegistrationField.alternatePhone,
        label: 'Teléfono alternativo (opcional)',
        hint: '10 dígitos',
        keyboardType: TextInputType.phone,
        icon: Icons.phone_outlined,
      ),
    ],
  );
}
