import 'package:flutter_test/flutter_test.dart';
import 'package:gesto_pago_app/core/network/api_client.dart';
import 'package:gesto_pago_app/features/auth/data/customer_profile_repository.dart';

class ProfileClient extends ApiClient {
  ProfileClient({this.email = 'cliente@example.com', this.total = 1})
    : super(null);

  final String email;
  final int total;
  final requests = <(String, Map<String, Object>, String?)>[];

  @override
  Future<Map<String, dynamic>> post(
    String path,
    Map<String, Object> body, {
    String? token,
    Duration timeout = const Duration(seconds: 15),
  }) async {
    requests.add((path, body, token));
    return {
      'codigo': 0,
      'datos': {
        'resultados': {
          'content': [
            {
              'nombre': ' Mariana ',
              'apellidoPaterno': ' López ',
              'apellidoMaterno': ' Cruz ',
              'correo': email,
            },
          ],
          'page': {'totalElements': total},
        },
      },
    };
  }
}

void main() {
  test(
    'consulta únicamente el correo autenticado y compone el nombre',
    () async {
      final client = ProfileClient(email: 'CLIENTE@example.com');
      final repository = CustomerProfileRepository(client);

      expect(
        await repository.loadName(' cliente@example.com ', 'sesion'),
        'Mariana López Cruz',
      );
      expect(client.requests, hasLength(1));
      final request = client.requests.single;
      expect(request.$1, 'clientes/buscar');
      expect(request.$2, {
        'correo': 'cliente@example.com',
        'parcial': false,
        'detalle': false,
        'pagina': 0,
        'tamanio': 1,
      });
      expect(request.$3, 'sesion');
    },
  );

  test('rechaza un nombre perteneciente a otro correo', () async {
    final repository = CustomerProfileRepository(
      ProfileClient(email: 'otra-persona@example.com'),
    );
    await expectLater(
      repository.loadName('cliente@example.com', 'sesion'),
      throwsA(isA<ApiException>()),
    );
  });

  test('rechaza una búsqueda que no identifica a un único cliente', () async {
    final repository = CustomerProfileRepository(ProfileClient(total: 2));
    await expectLater(
      repository.loadName('cliente@example.com', 'sesion'),
      throwsA(isA<ApiException>()),
    );
  });

  test('no envía una búsqueda sin correo', () async {
    final client = ProfileClient();
    await expectLater(
      CustomerProfileRepository(client).loadName('  ', 'sesion'),
      throwsA(isA<ApiException>()),
    );
    expect(client.requests, isEmpty);
  });
}
