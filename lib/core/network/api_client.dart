import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

import 'api_sender_io.dart'
    if (dart.library.js_interop) 'api_sender_web.dart'
    as sender;

class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.statusCode,
    this.serverMessage,
    this.fieldErrors = const {},
    this.outcomeUnknown = false,
    this.reason,
    this.retryAfter,
    this.details = const {},
  });
  final String message;
  final int? statusCode;
  final String? serverMessage;
  final Map<String, String> fieldErrors;
  final bool outcomeUnknown;
  final String? reason;
  final Duration? retryAfter;
  final Map<String, dynamic> details;
}

class ApiClient {
  const ApiClient(this.baseUrl);
  final Uri? baseUrl;
  static final _csrf = Expando<Future<String>>();
  static final _blocked = Expando<Map<String, DateTime>>();

  Future<String> _csrfToken() => _csrf[this] ??= _request('GET', 'auth/csrf')
      .then((response) {
        final data = response['datos'];
        if (data is! Map || data['token'] is! String) {
          throw const ApiException('No pudimos preparar una conexión segura.');
        }
        return data['token'] as String;
      })
      .catchError((Object error) {
        _csrf[this] = null;
        throw error;
      });

  Future<Map<String, dynamic>> post(
    String path,
    Map<String, Object> body, {
    String? token,
    Duration timeout = const Duration(seconds: 15),
  }) => _request('POST', path, body: body, token: token, timeout: timeout);

  Future<Map<String, dynamic>> getPublic(String path) => _request('GET', path);

  Future<Map<String, dynamic>> get(String path, {required String token}) =>
      _request('GET', path, token: token);

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, Object>? body,
    String? token,
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final base = baseUrl;
    if (base == null) {
      throw const ApiException(
        'Configura la dirección de la API para continuar.',
      );
    }

    final blockedUntil = _blocked[this]?[path];
    if (blockedUntil != null && blockedUntil.isAfter(DateTime.now())) {
      final wait = blockedUntil.difference(DateTime.now());
      throw ApiException(
        'Espera ${wait.inSeconds + 1} segundos antes de intentar de nuevo.',
        serverMessage:
            'Espera ${wait.inSeconds + 1} segundos antes de intentar de nuevo.',
        statusCode: 429,
        retryAfter: wait,
      );
    }
    try {
      return await _send(base, method, path, body, token, timeout);
    } on TimeoutException {
      throw ApiException(
        'El servidor tardó en responder. Intenta de nuevo.',
        outcomeUnknown: method == 'POST',
      );
    } on http.ClientException {
      throw ApiException(
        'No pudimos conectar. Revisa tu conexión e intenta de nuevo.',
        outcomeUnknown: method == 'POST',
      );
    } on FormatException {
      throw ApiException(
        'El servidor devolvió una respuesta inválida.',
        outcomeUnknown: method == 'POST',
      );
    }
  }

  Future<Map<String, dynamic>> _send(
    Uri base,
    String method,
    String path,
    Map<String, Object>? body,
    String? token,
    Duration timeout, {
    bool recoverCsrf = true,
  }) async {
    final prefix = base.path.replaceFirst(RegExp(r'/+$'), '');
    final response = await sender.sendRequest(
      base.replace(path: '$prefix/$path'),
      method,
      {
        'accept': 'application/json',
        if (kIsWeb) 'X-GestoPago-Client': 'WEB',
        if (kIsWeb && method != 'GET') 'X-CSRF-TOKEN': await _csrfToken(),
        if (token != null) 'authorization': 'Bearer $token',
        if (body != null) 'content-type': 'application/json',
      },
      body == null ? null : jsonEncode(body),
      timeout,
    );
    final raw = response.body;
    if (response.status < 200 || response.status >= 300) {
      final error = _readError(raw);
      if (kIsWeb && response.status == 403 && error.reason == 'CSRF_INVALIDO') {
        _csrf[this] = null;
        if (recoverCsrf) {
          return _send(
            base,
            method,
            path,
            body,
            token,
            timeout,
            recoverCsrf: false,
          );
        }
      }
      final retryAfter = response.status == 429
          ? Duration(seconds: (response.retryAfter ?? 60).clamp(1, 86400))
          : null;
      if (retryAfter != null) {
        (_blocked[this] ??= {})[path] = DateTime.now().add(retryAfter);
      }
      throw _responseError(
        response.status,
        authenticated: token != null,
        serverMessage: error.message,
        fieldErrors: error.fields,
        reason: error.reason,
        details: error.details,
        retryAfter: retryAfter,
      );
    }
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) return decoded;
    throw const FormatException();
  }

  ({
    String? message,
    Map<String, String> fields,
    String? reason,
    Map<String, dynamic> details,
  })
  _readError(String raw) {
    try {
      final error = jsonDecode(raw);
      if (error is Map<String, dynamic> && error['codigo'] == 1) {
        final message = error['mensaje'];
        final errors = error['errores'];
        return (
          message: message is String ? message : null,
          reason: error['motivo'] is String ? error['motivo'] as String : null,
          details: error['datos'] is Map<String, dynamic>
              ? Map.unmodifiable(error['datos'] as Map<String, dynamic>)
              : const {},
          fields: errors is Map
              ? Map.unmodifiable({
                  for (final entry in errors.entries)
                    if (entry.key is String && entry.value is String)
                      entry.key as String: entry.value as String,
                })
              : const {},
        );
      }
    } on FormatException {
      return (message: null, fields: const {}, reason: null, details: const {});
    }
    return (message: null, fields: const {}, reason: null, details: const {});
  }

  ApiException _responseError(
    int code, {
    required bool authenticated,
    required String? serverMessage,
    required Map<String, String> fieldErrors,
    required String? reason,
    required Map<String, dynamic> details,
    required Duration? retryAfter,
  }) {
    final message = switch (code) {
      400 =>
        authenticated
            ? 'La API no pudo procesar la solicitud.'
            : 'Revisa el correo y la contraseña.',
      401 =>
        authenticated
            ? 'Tu sesión ya no está activa. Inicia sesión de nuevo.'
            : 'El correo o la contraseña son incorrectos.',
      403 => 'La cuenta no tiene acceso. Verifica su estado.',
      429 =>
        'Espera ${retryAfter?.inSeconds ?? 60} segundos antes de intentar de nuevo.',
      _ => 'El servicio no está disponible. Intenta más tarde.',
    };
    return ApiException(
      message,
      statusCode: code,
      serverMessage: code == 429 ? message : serverMessage,
      retryAfter: retryAfter,
      fieldErrors: fieldErrors,
      reason: reason,
      details: details,
    );
  }
}
