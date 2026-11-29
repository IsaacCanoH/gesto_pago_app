import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import 'models/session_conflict.dart';
import 'models/auth_challenge.dart';
import 'models/auth_session.dart';

class AuthRepository {
  const AuthRepository(this.client, {this.useAuthenticator = false});
  final ApiClient client;
  final bool useAuthenticator;

  Future<AuthChallenge> signIn(String email, String password) async {
    final response = await client.post(
      useAuthenticator ? 'auth/totp/login' : 'auth/login',
      {'correo': email, 'contrasena': password},
    );
    return _readChallenge(response);
  }

  Future<AuthChallenge> resend(String id) async {
    final response = await client.post('auth/2fa/reenviar', {
      'idVerificacion': id,
    });
    return _readChallenge(response);
  }

  Future<AuthSession> verify(String id, String code) async {
    try {
      final response = await client.post('auth/2fa/verificar', {
        'idVerificacion': id,
        'codigo': code,
        'plataforma': kIsWeb ? 'WEB' : 'MOVIL',
      });
      return _readSession(response);
    } on ApiException catch (failure) {
      if (failure.statusCode != 409) rethrow;
      try {
        throw SessionConflict.fromJson(failure.details);
      } on FormatException {
        throw const ApiException(
          'No pudimos leer la confirmación de sesión. Inicia sesión de nuevo.',
        );
      }
    }
  }

  Future<AuthSession> replaceSession(String confirmation) async {
    final response = await client.post('auth/sesion/reemplazar', {
      'confirmacion': confirmation,
    });
    return _readSession(response);
  }

  Future<void> cancelReplacement(String confirmation) async {
    await client.post('auth/sesion/cancelar-reemplazo', {
      'confirmacion': confirmation,
    });
  }

  Future<void> checkSession(String token) async {
    final response = await client.get('auth/sesion', token: token);
    final data = response['datos'];
    if (response['codigo'] != 0 || data is! Map || data['activa'] != true) {
      throw const ApiException('No pudimos verificar la sesión.');
    }
  }

  AuthSession _readSession(Map<String, dynamic> response) {
    try {
      return AuthSession.fromJson(response['datos']);
    } on FormatException {
      throw const ApiException('No pudimos leer la sesión del servidor.');
    }
  }

  Future<AuthSession> refresh(String refreshToken) async {
    final response = await client.post('auth/refresh', {
      if (!kIsWeb) 'refreshToken': refreshToken,
    });
    try {
      return AuthSession.fromJson(response['datos']);
    } on FormatException {
      throw const ApiException('No pudimos leer la renovación de sesión.');
    }
  }

  Future<void> signOut(String token) async {
    try {
      final response = await client.post('auth/logout', {}, token: token);
      if (response['codigo'] != 0) {
        throw const ApiException('No pudimos confirmar el cierre de sesión.');
      }
    } on ApiException catch (failure) {
      if (failure.statusCode != 401) rethrow;
    }
  }

  AuthChallenge _readChallenge(Map<String, dynamic> response) {
    try {
      return AuthChallenge.fromJson(response['datos']);
    } on FormatException {
      throw const ApiException('No pudimos leer la verificación del servidor.');
    }
  }
}
