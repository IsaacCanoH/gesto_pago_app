import '../../../core/network/api_client.dart';
import '../domain/models/registration_field.dart';

class RegistrationAvailabilityRepository {
  const RegistrationAvailabilityRepository(this.client);
  final ApiClient client;

  Future<bool> available(RegistrationField field, String value) async {
    final response = await client.post('clientes/registro/disponibilidad', {
      'campo': field.apiName!,
      'valor': value,
    });
    final data = response['datos'];
    if (response['codigo'] != 0 ||
        data is! Map ||
        data['disponible'] is! bool) {
      throw const ApiException(
        'No pudimos verificar este dato. Intenta de nuevo.',
      );
    }
    return data['disponible'] as bool;
  }
}
