import 'package:gesto_pago_app/core/network/api_client.dart';

class RegistrationCatalogFixtureClient extends ApiClient {
  RegistrationCatalogFixtureClient() : super(null);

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
      {
        'id': '2122',
        'nombre': 'Asesor y analista en finanzas',
        'codigo': '2122',
      },
      {'id': '2641', 'nombre': 'Técnico eléctrico', 'codigo': '2641'},
      {
        'id': '2630',
        'nombre': 'Supervisor de mantenimiento mecánico, vehículos, instrumentación y refrigeración',
        'codigo': '2630',
        'descripcion': 'Supervisor de mecánicos y técnicos en mantenimiento y reparación de equipos mecánicos, vehículos de motor, instrumentos industriales y equipo de refrigeración',
      },
    ],
    'catalogos/paises/MX/estados': [
      {
        'id': 'MX-09',
        'nombre': 'Ciudad de México',
        'idPais': 'MX',
        'codigo': '09',
      },
      {'id': 'MX-11', 'nombre': 'Guanajuato', 'idPais': 'MX', 'codigo': '11'},
    ],
    'catalogos/paises/US/estados': [
      {'id': 'CSC-CA', 'nombre': 'California', 'idPais': 'US', 'codigo': 'CA'},
    ],
    'catalogos/estados/MX-09/municipios': [
      {
        'id': 'MX-09015',
        'nombre': 'Cuauhtémoc',
        'idEstado': 'MX-09',
        'codigo': '015',
      },
    ],
    'catalogos/estados/MX-11/municipios': [
      {
        'id': 'MX-11014',
        'nombre': 'Dolores Hidalgo Cuna de la Independencia Nacional',
        'idEstado': 'MX-11',
        'codigo': '014',
      },
    ],
    'catalogos/estados/CSC-CA/municipios': [],
  };

  @override
  Future<Map<String, dynamic>> getPublic(String path) async {
    requests.add(path);
    final data = responses[path];
    if (data == null) throw const ApiException('Catálogo no disponible');
    return {'codigo': 0, 'datos': data};
  }
}
