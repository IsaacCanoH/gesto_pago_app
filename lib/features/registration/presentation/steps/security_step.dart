import 'package:flutter/material.dart';

import '../../../../core/ui/desktop/desktop_icons.dart';

import '../../../../app/theme.dart';
import '../controllers/registration_form_controller.dart';
import '../widgets/registration_fields.dart';
import '../widgets/registration_password_strength.dart';

class SecurityStep extends StatelessWidget {
  const SecurityStep({super.key, required this.form});

  final RegistrationFormController form;

  @override
  Widget build(BuildContext context) => RegistrationFieldList(
    desktopGroups: const [
      [0, 1],
    ],
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PasswordField(
            form: form,
            field: RegistrationField.password,
            label: 'Contraseña',
          ),
          RegistrationPasswordStrength(
            controller: form[RegistrationField.password],
          ),
        ],
      ),
      _PasswordField(
        form: form,
        field: RegistrationField.passwordConfirmation,
        label: 'Confirmar contraseña',
      ),
    ],
  );
}

class _PasswordField extends StatefulWidget {
  const _PasswordField({
    required this.form,
    required this.field,
    required this.label,
  });

  final RegistrationFormController form;
  final RegistrationField field;
  final String label;

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) => RegistrationTextField(
    form: widget.form,
    field: widget.field,
    label: widget.label,
    obscureText: !_visible,
    autofillHints: const [AutofillHints.newPassword],
    suffix: IconButton(
      tooltip: _visible
          ? 'Ocultar ${widget.label.toLowerCase()}'
          : 'Mostrar ${widget.label.toLowerCase()}',
      onPressed: () => setState(() => _visible = !_visible),
      icon: DesktopIcon(
        _visible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        color: action,
      ),
    ),
  );
}
