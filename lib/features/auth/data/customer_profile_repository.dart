import '../../../core/network/api_client.dart';

class CustomerProfileRepository {
  const CustomerProfileRepository(this.client);

  final ApiClient client;

  Future<String> loadName(String email, String token) async {
    final address = email.trim();
    if (address.isEmpty) throw _invalidProfile;
    final response = await client.post('clientes/buscar', {
      'correo': address,
      'parcial': false,
      'detalle': false,
      'pagina': 0,
      'tamanio': 1,
    }, token: token);
    return _readName(response['datos'], address);
  }

  String _readName(Object? data, String address) {
    if (data is! Map<String, dynamic>) throw _invalidProfile;
    final results = data['resultados'];
    if (results is! Map<String, dynamic>) throw _invalidProfile;
    final content = results['content'];
    final page = results['page'];
    if (content is! List ||
        content.length != 1 ||
        page is! Map<String, dynamic> ||
        page['totalElements'] != 1) {
      throw _invalidProfile;
    }
    final customer = content.single;
    if (customer is! Map<String, dynamic> ||
        customer['correo'] is! String ||
        (customer['correo'] as String).trim().toLowerCase() !=
            address.toLowerCase()) {
      throw _invalidProfile;
    }
    final firstName = customer['nombre'];
    if (firstName is! String || firstName.trim().isEmpty) throw _invalidProfile;
    return [
      firstName.trim(),
      for (final field in ['apellidoPaterno', 'apellidoMaterno'])
        if (customer[field] case final String value
            when value.trim().isNotEmpty)
          value.trim(),
    ].join(' ');
  }

  static const _invalidProfile = ApiException(
    'No pudimos consultar el nombre del cliente.',
  );
}
