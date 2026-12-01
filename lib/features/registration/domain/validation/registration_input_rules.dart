import 'dart:convert';

import '../models/registration_field.dart';
import 'registration_address_rules.dart';

typedef RegistrationInputIssue = ({String message, bool limit});

class RegistrationInputRules {
  static final _letters = RegExp(r'^[\p{L} ]*$', unicode: true);
  static final _address = RegExp(r'^[\p{L}\p{M}\p{N} ]*$', unicode: true);
  static final _postal = RegExp(r'^[\p{L}\p{N} -]*$', unicode: true);
  static final _digits = RegExp(r'^[0-9]*$');
  static final _curpCharacters = RegExp(r'^[A-Z0-9]*$');
  static final _rfcCharacters = RegExp(r'^[A-Z0-9&Ñ]*$');
  static final _decimal = RegExp(r'^[0-9]{0,13}(?:[.,][0-9]{0,2})?$');

  static String? error(
    RegistrationField field,
    String text, {
    bool manualAddress = false,
  }) => issue(field, text, manualAddress: manualAddress)?.message;

  static RegistrationInputIssue? issue(
    RegistrationField field,
    String text, {
    bool manualAddress = false,
  }) {
    if (manualAddress &&
        RegistrationAddressRules.manualFields.contains(field) &&
        !_address.hasMatch(text)) {
      return (message: 'Solo admite letras, números y espacios.', limit: false);
    }
    if (manualAddress &&
        field == RegistrationField.postalCode &&
        !_postal.hasMatch(text)) {
      return (
        message: 'Solo admite letras, números, espacios y guion.',
        limit: false,
      );
    }
    if (field.digitsOnly &&
        !(manualAddress && field == RegistrationField.postalCode) &&
        !_digits.hasMatch(text)) {
      return (message: 'Solo admite números.', limit: false);
    }
    if ({
          RegistrationField.name,
          RegistrationField.middleName,
          RegistrationField.paternalSurname,
          RegistrationField.maternalSurname,
        }.contains(field) &&
        !_letters.hasMatch(text)) {
      return (message: 'Solo admite letras y espacios.', limit: false);
    }
    if (field == RegistrationField.curp &&
        !_curpCharacters.hasMatch(text.toUpperCase())) {
      return (message: 'La CURP solo admite letras y números.', limit: false);
    }
    if (field == RegistrationField.rfc &&
        !_rfcCharacters.hasMatch(text.toUpperCase())) {
      return (
        message: 'El RFC solo admite letras, números, Ñ y &.',
        limit: false,
      );
    }
    if (field == RegistrationField.monthlyIncome && !_decimal.hasMatch(text)) {
      final validCharacters = RegExp(r'^[0-9]*(?:[.,][0-9]*)?$').hasMatch(text);
      return (
        message: validCharacters
            ? 'Admite hasta 13 enteros y 2 decimales, con un solo separador decimal.'
            : 'Solo admite números y un separador decimal.',
        limit: validCharacters,
      );
    }
    if ((field == RegistrationField.password ||
            field == RegistrationField.passwordConfirmation) &&
        utf8.encode(text).length > 72) {
      return (
        message: 'La contraseña supera el tamaño permitido.',
        limit: true,
      );
    }
    final maxLength = field == RegistrationField.postalCode && manualAddress
        ? 20
        : field.maxLength;
    if (text.length > maxLength) {
      return (
        message: field.digitsOnly
            ? 'Admite como máximo $maxLength dígitos.'
            : 'Admite como máximo $maxLength caracteres.',
        limit: true,
      );
    }
    return null;
  }
}
