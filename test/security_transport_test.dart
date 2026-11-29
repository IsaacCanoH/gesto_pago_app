import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gesto_pago_app/core/network/api_client.dart';
import 'package:gesto_pago_app/features/auth/data/models/auth_session.dart';

void main() {
  test('respeta Retry-After sin reenviar operaciones bloqueadas', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    var requests = 0;
    final subscription = server.listen((request) async {
      requests++;
      request.response.statusCode = 429;
      request.response.headers.set('Retry-After', '25');
      request.response.headers.contentType = ContentType.json;
      request.response.write(
        jsonEncode({'codigo': 1, 'mensaje': 'Demasiadas solicitudes'}),
      );
      await request.response.close();
    });
    addTearDown(subscription.cancel);
    final client = ApiClient(Uri.parse('http://127.0.0.1:${server.port}'));
    await expectLater(
      client.post('pagos', {}),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'estado', 429)
            .having((e) => e.retryAfter?.inSeconds, 'espera', 25),
      ),
    );
    await expectLater(
      client.post('pagos', {}),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'estado', 429)),
    );
    expect(requests, 1);
  });

  test('lee una sesión web sin exponer refresh token', () {
    final now = DateTime.now().toUtc();
    final session = AuthSession.fromJson({
      'token': 'acceso',
      'expiraEn': now.add(const Duration(minutes: 10)).toIso8601String(),
      'refreshExpiraEn': now.add(const Duration(days: 7)).toIso8601String(),
      'renovacionPorCookie': true,
    });
    expect(session.refreshToken, isNull);
    expect(session.canRefresh, isTrue);
    expect(session.refreshInCookie, isTrue);
  });
}
