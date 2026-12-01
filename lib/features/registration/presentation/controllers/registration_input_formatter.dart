import 'package:flutter/services.dart';

import '../../domain/models/registration_field.dart';
import '../../domain/validation/registration_input_rules.dart';

class RegistrationInputFormatter extends TextInputFormatter {
  RegistrationInputFormatter(
    this.field, {
    required this.onError,
    this.manualAddress,
  });

  final RegistrationField field;
  final bool Function()? manualAddress;
  final void Function(String?) onError;
  TextEditingValue _accepted = TextEditingValue.empty;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (RegistrationInputRules.error(
              field,
              oldValue.text,
              manualAddress: manualAddress?.call() ?? false,
            ) ==
            null &&
        oldValue.composing.isCollapsed) {
      _accepted = oldValue;
    }
    if (!newValue.composing.isCollapsed) return newValue;
    final candidate = field.uppercase
        ? newValue.copyWith(text: newValue.text.toUpperCase())
        : newValue;
    final issue = RegistrationInputRules.issue(
      field,
      candidate.text,
      manualAddress: manualAddress?.call() ?? false,
    );
    onError(issue?.limit == true ? null : issue?.message);
    if (issue != null) return _accepted.copyWith(composing: TextRange.empty);
    return _accepted = candidate;
  }
}
