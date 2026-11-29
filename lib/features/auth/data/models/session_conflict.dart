class SessionConflict implements Exception {
  const SessionConflict({
    required this.confirmation,
    required this.expiresAt,
    required this.platform,
  });

  factory SessionConflict.fromJson(Map<String, dynamic> json) {
    final confirmation = json['confirmacion'];
    final date = json['expiraEn'];
    final expires = date is String ? DateTime.tryParse(date) : null;
    final platform = json['plataformaActiva'];
    if (confirmation is! String ||
        !RegExp(r'^[A-Za-z0-9_-]{43}$').hasMatch(confirmation) ||
        expires == null ||
        !expires.isAfter(DateTime.now()) ||
        !['WEB', 'MOVIL', 'DESCONOCIDA'].contains(platform)) {
      throw const FormatException();
    }
    return SessionConflict(
      confirmation: confirmation,
      expiresAt: expires,
      platform: platform as String,
    );
  }

  final String confirmation;
  final DateTime expiresAt;
  final String platform;

  String get description => switch (platform) {
    'WEB' => 'Ya tienes una sesión activa en la web.',
    'MOVIL' => 'Ya tienes una sesión activa en la aplicación móvil.',
    _ => 'Ya tienes una sesión activa en otro dispositivo.',
  };

  @override
  String toString() => 'SessionConflict';
}
