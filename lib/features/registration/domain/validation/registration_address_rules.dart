import '../models/registration_field.dart';

class RegistrationAddressRules {
  static bool isMexico(String country) => RegExp(
    r'^(méxico|mexico|mx)$',
    caseSensitive: false,
  ).hasMatch(country.trim());

  static bool isManual(String country) =>
      country.trim().isNotEmpty && !isMexico(country);

  static const manualFields = {
    RegistrationField.state,
    RegistrationField.municipality,
    RegistrationField.neighborhood,
    RegistrationField.street,
    RegistrationField.exteriorNumber,
    RegistrationField.interiorNumber,
  };
}
