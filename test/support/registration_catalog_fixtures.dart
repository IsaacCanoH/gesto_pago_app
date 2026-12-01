import 'package:gesto_pago_app/core/network/api_client.dart';

class RegistrationCatalogFixtureClient extends ApiClient {
  RegistrationCatalogFixtureClient() : super(null);

  @override
  Future<Map<String, dynamic>> post(
    String path,
    Map<String, Object> body, {
    String? token,
    Duration timeout = const Duration(seconds: 15),
  }) async {
    if (path == 'clientes/registro/correo/solicitar') {
      return {
        'codigo': 0,
        'datos': {
          'idVerificacion': '11111111-2222-4333-8444-555555555555',
          'expiraEn': DateTime.now()
              .add(const Duration(minutes: 5))
              .toIso8601String(),
          'reenviarEn': DateTime.now()
              .add(const Duration(seconds: 60))
              .toIso8601String(),
        },
      };
    }
    if (path == 'clientes/registro/correo/confirmar') {
      return {
        'codigo': 0,
        'datos': {
          'verificadoHasta': DateTime.now()
              .add(const Duration(minutes: 30))
              .toIso8601String(),
        },
      };
    }
    if (path == 'clientes/registro/disponibilidad') {
      return {
        'codigo': 0,
        'datos': {'disponible': true},
      };
    }
    return super.post(path, body, token: token, timeout: timeout);
  }

  final requests = <String>[];
  final responses = <String, List<Map<String, Object>>>{
    'catalogos/paises': [
      {'id': 'MX', 'nombre': 'México', 'codigo': 'MX'},
      {'id': 'US', 'nombre': 'Estados Unidos', 'codigo': 'US'},
    ],
    'catalogos/nacionalidades': [
      {'id': 'MX', 'nombre': 'Mexicana', 'idPais': 'MX'},
      {'id': 'US', 'nombre': 'Estadounidense', 'idPais': 'US'},
    ],
    'catalogos/ocupaciones': [
      {'id': 'carpintero', 'nombre': 'Carpintero'},
      {'id': 'electricista', 'nombre': 'Electricista'},
      {'id': 'trabajador-social', 'nombre': 'Trabajador social'},
    ],
  };

  @override
  Future<Map<String, dynamic>> getPublic(String path) async {
    requests.add(path);
    if (path.startsWith('catalogos/codigos-postales/')) {
      final code = path.split('/').last;
      if (code == '00000') {
        throw const ApiException('No encontrado', statusCode: 404);
      }
      return {
        'codigo': 0,
        'datos': {
          'codigoPostal': code,
          'pais': 'México',
          'estado': code == '37800' ? 'Guanajuato' : 'Ciudad de México',
          'municipio': code == '37800'
              ? 'Dolores Hidalgo Cuna de la Independencia Nacional'
              : 'Cuauhtémoc',
          'colonias': [
            {
              'nombre': code == '37800' ? 'Centro Dolores Hidalgo' : 'Centro',
              'ciudad': code == '37800'
                  ? 'Dolores Hidalgo'
                  : 'Ciudad de México',
            },
            if (code == '06700')
              {'nombre': 'Roma Norte', 'ciudad': 'Ciudad de México'},
          ],
        },
      };
    }
    final data = responses[path];
    if (data == null) throw const ApiException('Catálogo no disponible');
    return {'codigo': 0, 'datos': data};
  }
}
