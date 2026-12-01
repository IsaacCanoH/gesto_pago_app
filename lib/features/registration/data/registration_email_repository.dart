import '../../../core/network/api_client.dart';

class RegistrationEmailRepository {
  const RegistrationEmailRepository(this.client);
  final ApiClient client;

  Future<RegistrationEmailChallenge> request(String email) async {
    final response = await client.post('clientes/registro/correo/solicitar', {
      'correo': email,
    });
    final data = response['datos'];
    if (response['codigo'] != 0 ||
        data is! Map ||
        data['idVerificacion'] is! String) {
      throw const ApiException(
        'No pudimos enviar el código. Intenta de nuevo.',
      );
    }
    final expires = DateTime.tryParse(data['expiraEn']?.toString() ?? '');
    final resend = DateTime.tryParse(data['reenviarEn']?.toString() ?? '');
    if (expires == null || resend == null) {
      throw const ApiException('La respuesta de verificación no es válida.');
    }
    return RegistrationEmailChallenge(
      data['idVerificacion'] as String,
      expires,
      resend,
    );
  }

  Future<DateTime> confirm(String id, String code) async {
    final response = await client.post('clientes/registro/correo/confirmar', {
      'idVerificacion': id,
      'codigo': code,
    });
    final data = response['datos'];
    final expires = data is Map
        ? DateTime.tryParse(data['verificadoHasta']?.toString() ?? '')
        : null;
    if (response['codigo'] != 0 || expires == null) {
      throw const ApiException(
        'No pudimos confirmar el código. Intenta de nuevo.',
      );
    }
    return expires;
  }
}

class RegistrationEmailChallenge {
  const RegistrationEmailChallenge(this.id, this.expiresAt, this.resendAt);
  final String id;
  final DateTime expiresAt;
  final DateTime resendAt;
}
