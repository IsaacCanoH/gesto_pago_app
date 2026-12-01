import 'dart:math' as math;

import '../models/registration_field.dart';
import 'registration_input_rules.dart';
import 'registration_address_rules.dart';
import 'password_assessment.dart';

class RegistrationValidator {
  RegistrationValidator({DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final DateTime Function() _now;

  static final _curp = RegExp(r'^[A-Z]{4}[0-9]{6}[HM][A-Z]{5}[A-Z0-9][0-9]$');
  static final _rfc = RegExp(r'^[A-Z&Ñ]{4}[0-9]{6}[A-Z0-9]{3}$');
  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static final _phone = RegExp(r'^[0-9]{10}$');
  static final _income = RegExp(r'^[0-9]{1,13}(?:[.,][0-9]{1,2})?$');

  static DateTime? parseBirthDate(String value) {
    final match = RegExp(r'^([0-9]{2})/([0-9]{2})/([0-9]{4})$')
        .firstMatch(value);
    if (match == null) return null;
    final day = int.parse(match[1]!);
    final month = int.parse(match[2]!);
    final year = int.parse(match[3]!);
    final date = DateTime(year, month, day);
    return date.year == year && date.month == month && date.day == day
        ? date
        : null;
  }

  String? validate(
    RegistrationField field,
    Map<RegistrationField, String> values,
  ) {
    final raw = values[field] ?? '';
    final value = field.secret ? raw : raw.trim();
    if (value.isEmpty) {
      return field.optional ? null : 'Este campo es obligatorio.';
    }
    final manualAddress = RegistrationAddressRules.isManual(
      values[RegistrationField.country] ?? '',
    );
    final inputError = RegistrationInputRules.error(
      field,
      value,
      manualAddress: manualAddress,
    );
    if (inputError != null) return inputError;
    if ({
      RegistrationField.name,
      RegistrationField.middleName,
      RegistrationField.paternalSurname,
      RegistrationField.maternalSurname,
    }.contains(field)) {
      if (value.length < 2) {
        return 'Ingresa entre 2 y 50 caracteres.';
      }
      return null;
    }

    return switch (field) {
      RegistrationField.birthDate => _validateBirthDate(value),
      RegistrationField.curp =>
        _curp.hasMatch(value.toUpperCase())
            ? null
            : 'Ingresa una CURP válida de 18 caracteres.',
      RegistrationField.rfc =>
        _rfc.hasMatch(value.toUpperCase())
            ? null
            : 'Ingresa un RFC válido de 13 caracteres.',
      RegistrationField.email =>
        value.length > 100 || !_email.hasMatch(value)
            ? 'Ingresa un correo electrónico válido de hasta 100 caracteres.'
            : value.toLowerCase().endsWith('@gmail.com')
            ? null
            : 'Regístrate con un correo de Gmail (@gmail.com).',
      RegistrationField.mobilePhone || RegistrationField.alternatePhone =>
        _phone.hasMatch(value) ? null : 'Ingresa exactamente 10 dígitos.',
      RegistrationField.postalCode =>
        manualAddress
            ? RegExp(
                    r'^[\p{L}\p{N}][\p{L}\p{N} -]{0,19}$',
                    unicode: true,
                  ).hasMatch(value)
                  ? null
                  : 'Ingresa un código postal válido de hasta 20 caracteres.'
            : RegExp(r'^[0-9]{5}$').hasMatch(value)
            ? null
            : 'Ingresa exactamente 5 dígitos.',
      RegistrationField.monthlyIncome => _validateIncome(value),
      RegistrationField.password => PasswordAssessment(value).error,
      RegistrationField.passwordConfirmation =>
        value == values[RegistrationField.password]
            ? null
            : 'Las contraseñas no coinciden.',
      _ => null,
    };
  }

  String? _validateBirthDate(String value) {
    final date = parseBirthDate(value);
    if (date == null) return 'Selecciona una fecha de nacimiento válida.';
    final now = _now();
    final today = DateTime(now.year, now.month, now.day);
    if (!date.isBefore(today)) return 'La fecha debe ser anterior a hoy.';
    final year = today.year - 18;
    final lastDay = DateTime(year, today.month + 1, 0).day;
    final cutoff = DateTime(year, today.month, math.min(today.day, lastDay));
    if (date.isAfter(cutoff)) return 'Debes tener 18 años o más.';
    return null;
  }

  String? _validateIncome(String value) {
    if (!_income.hasMatch(value)) {
      return 'Usa hasta 13 enteros y 2 decimales, sin separadores de miles.';
    }
    return num.parse(value.replaceAll(',', '.')) > 0
        ? null
        : 'Ingresa un importe mayor a cero.';
  }
}
