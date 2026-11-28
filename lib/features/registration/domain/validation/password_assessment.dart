import 'dart:convert';

enum PasswordRequirement { length, uppercase, lowercase, number, symbol }

class PasswordAssessment {
  PasswordAssessment(String value)
    : isEmpty = value.isEmpty,
      hasValidFormat = !_lineBreak.hasMatch(value),
      requirements = Map.unmodifiable({
        PasswordRequirement.length:
            value.length >= 8 &&
            value.length <= 64 &&
            utf8.encode(value).length <= 72,
        PasswordRequirement.uppercase: _upper.hasMatch(value),
        PasswordRequirement.lowercase: _lower.hasMatch(value),
        PasswordRequirement.number: _number.hasMatch(value),
        PasswordRequirement.symbol: _symbol.hasMatch(value),
      });

  static final _upper = RegExp(r'\p{Lu}', unicode: true);
  static final _lower = RegExp(r'\p{Ll}', unicode: true);
  static final _number = RegExp(r'[0-9]');
  static final _symbol = RegExp(r'[^\p{L}\p{N}\s]', unicode: true);
  static final _lineBreak = RegExp(r'[\r\n\u0085\u2028\u2029]');

  final bool isEmpty;
  final bool hasValidFormat;
  final Map<PasswordRequirement, bool> requirements;

  int get completed => requirements.values.where((met) => met).length;
  bool get isValid => completed == requirements.length && hasValidFormat;
  double get progress =>
      isValid ? 1 : completed.clamp(0, 4) / requirements.length;

  String? get error {
    if (requirements[PasswordRequirement.length] != true) {
      return 'Usa de 8 a 64 caracteres, hasta 72 bytes.';
    }
    if (!hasValidFormat) return 'La contraseña no admite saltos de línea.';
    if (!isValid) return 'Incluye mayúscula, minúscula, número y símbolo.';
    return null;
  }
}
