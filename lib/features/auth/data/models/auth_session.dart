class AuthSession {
  const AuthSession({
    required this.token,
    required this.expiresAt,
    this.refreshToken,
    this.refreshInCookie = false,
    this.refreshExpiresAt,
  });

  factory AuthSession.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) throw const FormatException();
    final token = json['token'];
    final expiresAt = _readDate(json['expiraEn']);
    final refresh = json['refreshToken'];
    final inCookie = json['renovacionPorCookie'] == true;
    final refreshExpiry = _readDate(json['refreshExpiraEn']);
    if (token is! String ||
        token.trim().isEmpty ||
        expiresAt == null ||
        !expiresAt.isAfter(DateTime.now())) {
      throw const FormatException();
    }
    if ((inCookie || refresh != null || json['refreshExpiraEn'] != null) &&
        ((!inCookie && (refresh is! String || refresh.trim().isEmpty)) ||
            (inCookie && refresh != null) ||
            refreshExpiry == null ||
            !refreshExpiry.isAfter(DateTime.now()))) {
      throw const FormatException();
    }
    return AuthSession(
      token: token,
      expiresAt: expiresAt,
      refreshToken: refresh as String?,
      refreshInCookie: inCookie,
      refreshExpiresAt: refreshExpiry,
    );
  }

  static DateTime? _readDate(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;

  final String token;
  final DateTime expiresAt;
  final String? refreshToken;
  final bool refreshInCookie;
  bool get canRefresh => refreshInCookie || refreshToken != null;
  final DateTime? refreshExpiresAt;

  DateTime get sessionExpiresAt => refreshExpiresAt ?? expiresAt;
}
