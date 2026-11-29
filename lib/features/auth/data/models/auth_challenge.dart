import 'totp_enrollment.dart';

enum AuthMethod { email, totp }

class AuthChallenge {
  const AuthChallenge({
    required this.id,
    required this.expiresAt,
    required this.resendAt,
    this.method = AuthMethod.email,
    this.enrollment,
  });

  factory AuthChallenge.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) throw const FormatException();
    final id = json['idVerificacion'];
    final expiresAt = _readDate(json['expiraEn']);
    final resendAt = _readDate(json['reenviarDesde']);
    final method = switch (json['metodo']) {
      null || 'CORREO' => AuthMethod.email,
      'TOTP' => AuthMethod.totp,
      _ => throw const FormatException(),
    };
    if (id is! String ||
        id.trim().isEmpty ||
        expiresAt == null ||
        (method == AuthMethod.email && resendAt == null)) {
      throw const FormatException();
    }
    final requiresEnrollment = json['requiereVinculacion'] == true;
    if (requiresEnrollment && method != AuthMethod.totp) {
      throw const FormatException();
    }
    if (!requiresEnrollment &&
        (json['claveConfiguracion'] != null ||
            json['uriConfiguracion'] != null)) {
      throw const FormatException();
    }
    return AuthChallenge(
      id: id,
      expiresAt: expiresAt,
      resendAt: resendAt,
      method: method,
      enrollment: requiresEnrollment ? TotpEnrollment.fromJson(json) : null,
    );
  }

  static DateTime? _readDate(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;

  final String id;
  final DateTime expiresAt;
  final DateTime? resendAt;
  final AuthMethod method;
  final TotpEnrollment? enrollment;

  bool get isTotp => method == AuthMethod.totp;
}
