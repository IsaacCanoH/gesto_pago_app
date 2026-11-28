import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gesto_pago_app/core/network/api_client.dart';
import 'package:gesto_pago_app/features/auth/data/auth_repository.dart';
import 'package:gesto_pago_app/features/auth/data/models/session_conflict.dart';

Map<String, dynamic> conflictData() => {
  'confirmacion': 'A' * 43,
  'expiraEn': DateTime.now().add(const Duration(minutes: 2)).toIso8601String(),
  'plataformaActiva': 'WEB',
};

void main() {
  test(
    'HTTP conserva conflicto tipado, confirma sin JWT y consulta con Bearer',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final requests = <(String, String?, Map<String, dynamic>?)>[];
      final subscription = server.listen((request) async {
        final raw = await utf8.decoder.bind(request).join();
        requests.add((
          request.uri.path,
          request.headers.value('authorization'),
          raw.isEmpty ? null : jsonDecode(raw) as Map<String, dynamic>,
        ));
        request.response.headers.contentType = ContentType.json;
        switch (request.uri.path) {
          case '/auth/2fa/verificar':
            request.response.statusCode = 409;
            request.response.write(
              jsonEncode({
                'codigo': 1,
                'mensaje': 'Sesión activa',
                'datos': conflictData(),
              }),
            );
          case '/auth/sesion/reemplazar':
            request.response.write(
              jsonEncode({
                'codigo': 0,
                'datos': {
                  'token': 'nuevo-jwt',
                  'expiraEn': DateTime.now()
                      .add(const Duration(minutes: 10))
                      .toIso8601String(),
                },
              }),
            );
          case '/auth/sesion/cancelar-reemplazo':
            request.response.write('{"codigo":0}');
          case '/auth/sesion':
            request.response.statusCode = 401;
            request.response.write(
              jsonEncode({
                'codigo': 1,
                'mensaje': 'Sesión cerrada',
                'motivo': 'SESION_SUSTITUIDA',
              }),
            );
        }
        await request.response.close();
      });
      addTearDown(subscription.cancel);
      final repository = AuthRepository(
        ApiClient(Uri.parse('http://127.0.0.1:${server.port}')),
      );
      SessionConflict? conflict;
      try {
        await repository.verify('reto', '012345');
      } on SessionConflict catch (error) {
        conflict = error;
      }
      expect(conflict?.platform, 'WEB');
      expect(
        (await repository.replaceSession(conflict!.confirmation)).token,
        'nuevo-jwt',
      );
      await repository.cancelReplacement(conflict.confirmation);
      await expectLater(
        repository.checkSession('nuevo-jwt'),
        throwsA(
          isA<ApiException>().having(
            (error) => error.reason,
            'motivo',
            'SESION_SUSTITUIDA',
          ),
        ),
      );
      expect(requests[0].$3, {
        'idVerificacion': 'reto',
        'codigo': '012345',
        'plataforma': 'MOVIL',
      });
      expect(requests[1].$2, isNull);
      expect(requests[1].$3, {'confirmacion': 'A' * 43});
      expect(requests[3].$2, 'Bearer nuevo-jwt');
      expect(conflict.toString(), isNot(contains('A' * 43)));
    },
  );
}
