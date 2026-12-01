import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import '../../../../core/ui/app_widgets.dart';
import '../../../../core/ui/code_input.dart';
import '../controllers/registration_email_controller.dart';

class RegistrationEmailDialog extends StatefulWidget {
  const RegistrationEmailDialog({super.key, required this.controller});
  final RegistrationEmailController controller;
  @override
  State<RegistrationEmailDialog> createState() =>
      _RegistrationEmailDialogState();
}

class _RegistrationEmailDialogState extends State<RegistrationEmailDialog> {
  final _code = TextEditingController();
  bool _submitting = false;
  String? _attempted;

  Future<void> _confirm() async {
    final code = _code.text;
    if (_submitting || widget.controller.busy || code.length != 6) return;
    _submitting = true;
    _attempted = code;
    try {
      if (await widget.controller.confirm(code) && mounted) {
        Navigator.of(context).pop();
      }
    } finally {
      _submitting = false;
    }
  }

  Future<void> _resend() async {
    if (await widget.controller.send() && mounted) {
      _code.clear();
      _attempted = null;
    }
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (context, _) {
      final model = widget.controller;
      return PopScope(
        canPop: !model.busy,
        child: Dialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: line),
          ),
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 24,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const BrandMark(),
                    const SizedBox(height: 24),
                    Text(
                      'Verifica tu correo',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(color: ink, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Ingresa el código de seis dígitos enviado a ${model.email.text.trim()}.',
                      style: const TextStyle(color: muted, height: 1.5),
                    ),
                    const SizedBox(height: 24),
                    CodeInput(
                      controller: _code,
                      label: 'Código de verificación del correo',
                      enabled: !model.busy,
                      hasError: model.error != null,
                      autofillHints: const [AutofillHints.oneTimeCode],
                      onChanged: (code) {
                        if (code.length == 6 && code != _attempted) _confirm();
                      },
                      onSubmitted: (_) => _confirm(),
                    ),
                    if (model.error case final message?) FieldError(message),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: model.busy ? null : _confirm,
                      child: Text(
                        model.busy ? 'Verificando…' : 'Confirmar código',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: model.busy || model.resendSeconds > 0
                          ? null
                          : _resend,
                      child: Text(
                        model.resendSeconds > 0
                            ? 'Reenviar código en ${model.resendSeconds} s'
                            : 'Reenviar código',
                      ),
                    ),
                    TextButton(
                      onPressed: model.busy
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: const Text('Volver al registro'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
