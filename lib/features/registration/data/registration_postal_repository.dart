import '../../../core/network/api_client.dart';
import '../domain/models/registration_postal_address.dart';

class RegistrationPostalRepository {
  RegistrationPostalRepository(this.client);
  final ApiClient client;
  final _cache = <String, RegistrationPostalAddress>{};
  final _pending = <String, Future<RegistrationPostalAddress>>{};

  Future<RegistrationPostalAddress> lookup(String postalCode) {
    if (!RegExp(r'^[0-9]{5}$').hasMatch(postalCode)) {
      throw ArgumentError('El código postal debe tener cinco dígitos');
    }
    final cached = _cache[postalCode];
    if (cached != null) return Future.value(cached);
    return _pending.putIfAbsent(postalCode, () => _fetch(postalCode));
  }

  Future<RegistrationPostalAddress> _fetch(String postalCode) async {
    try {
      final response = await client.getPublic(
        'catalogos/codigos-postales/$postalCode',
      );
      if (response['codigo'] != 0) throw const FormatException();
      final address = RegistrationPostalAddress.fromJson(
        response['datos'],
        postalCode,
      );
      if (_cache.length >= 64) _cache.remove(_cache.keys.first);
      return _cache[postalCode] = address;
    } on FormatException {
      throw const ApiException(
        'No pudimos leer la dirección. Intenta de nuevo.',
      );
    } on ApiException catch (failure) {
      if (failure.statusCode == 404) {
        throw const ApiException(
          'No encontramos ese código postal en México.',
          statusCode: 404,
        );
      }
      if (failure.statusCode == 429 || failure.statusCode == null) rethrow;
      throw const ApiException(
        'No pudimos consultar el código postal. Intenta de nuevo.',
      );
    } finally {
      _pending.remove(postalCode);
    }
  }
}
