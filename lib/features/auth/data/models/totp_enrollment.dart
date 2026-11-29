class TotpEnrollment {
  const TotpEnrollment({required this.key, required this.uri});

  factory TotpEnrollment.fromJson(Map<String, dynamic> json) {
    final key = json['claveConfiguracion'];
    final rawUri = json['uriConfiguracion'];
    if (key is! String ||
        !RegExp(r'^[A-Z2-7]{32}$').hasMatch(key) ||
        rawUri is! String) {
      throw const FormatException();
    }
    final uri = Uri.tryParse(rawUri);
    if (uri == null ||
        uri.scheme != 'otpauth' ||
        uri.host != 'totp' ||
        uri.pathSegments.length != 1 ||
        !uri.pathSegments.single.startsWith('Gesto Pago:') ||
        uri.queryParameters['secret'] != key ||
        uri.queryParameters['issuer'] != 'Gesto Pago' ||
        uri.queryParameters['algorithm'] != 'SHA1' ||
        uri.queryParameters['digits'] != '6' ||
        uri.queryParameters['period'] != '30') {
      throw const FormatException();
    }
    return TotpEnrollment(key: key, uri: uri);
  }

  final String key;
  final Uri uri;

  String get account => uri.pathSegments.single;
}
