import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gesto_pago_app/core/network/api_client.dart';
import 'package:gesto_pago_app/features/auth/data/auth_repository.dart';

void main() {
  const base = String.fromEnvironment('SECURITY_TEST_API_URL');
  test('navegador envía cookies HttpOnly y CSRF sin exponer refresh', () async {
    final auth = AuthRepository(ApiClient(Uri.parse(base)));
    final session = await auth.verify('reto-de-transporte', '123456');
    expect(session.refreshToken, isNull);
    expect(session.refreshInCookie, isTrue);
    final renewed = await auth.refresh('');
    expect(renewed.token, 'renovado');
    expect(renewed.refreshToken, isNull);
    expect(renewed.refreshInCookie, isTrue);
  }, skip: !kIsWeb || base.isEmpty);
}
