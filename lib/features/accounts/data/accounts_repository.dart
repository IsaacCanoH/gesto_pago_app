import '../../../core/network/api_client.dart';
import 'models/managed_account.dart';

class AccountsRepository {
  const AccountsRepository(this.client);
  final ApiClient client;

  Future<List<ManagedAccount>> load(String token) async {
    final response = await client.get('cuentas/propias/gestion', token: token);
    final data = response['datos'];
    if (response['codigo'] != 0 || data is! List) throw _invalidResponse;

    try {
      return List.unmodifiable(data.map(ManagedAccount.fromJson));
    } on FormatException {
      throw _invalidResponse;
    }
  }

  static const _invalidResponse = ApiException('No pudimos leer tus cuentas.');
}
