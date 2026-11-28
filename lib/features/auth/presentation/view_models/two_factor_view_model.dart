import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/network/api_client.dart';
import '../../data/auth_repository.dart';
import '../../data/models/auth_challenge.dart';
import '../../data/models/auth_session.dart';
import '../../data/models/session_conflict.dart';
import '../../data/models/totp_enrollment.dart';

class TwoFactorViewModel extends ChangeNotifier {
  TwoFactorViewModel(this.repository, this._challenge) {
    if (!expired) _timer = Timer.periodic(const Duration(seconds: 1), _onTick);
  }

  final AuthRepository repository;
  AuthChallenge _challenge;
  Timer? _timer;
  bool _disposed = false;

  bool verifying = false;
  bool resending = false;
  bool replacing = false;
  bool cancelling = false;
  SessionConflict? conflict;
  bool _invalidated = false;
  bool _verified = false;
  bool _cancelled = false;
  String? error;
  String? notice;

  bool get busy => verifying || resending || replacing || cancelling;
  bool get isTotp => _challenge.isTotp;
  TotpEnrollment? get enrollment => _challenge.enrollment;

  bool get expired =>
      !(conflict?.expiresAt ?? _challenge.expiresAt).isAfter(DateTime.now());

  int get resendWaitSeconds {
    final resendAt = _challenge.resendAt;
    if (isTotp || resendAt == null) return 0;
    final milliseconds = resendAt.difference(DateTime.now()).inMilliseconds;
    return milliseconds <= 0 ? 0 : (milliseconds + 999) ~/ 1000;
  }

  bool get needsNewLogin => expired || _invalidated;

  bool get canVerify =>
      !busy && !needsNewLogin && !_verified && conflict == null;
  bool get canReplace =>
      !busy && !needsNewLogin && !_verified && conflict != null;
  bool get canResend => !isTotp && canVerify && resendWaitSeconds == 0;

  void clearError() {
    if (error == null || _invalidated) return;
    error = null;
    notifyListeners();
  }

  Future<AuthSession?> verify(String code) async {
    if (!canVerify) return null;
    notice = null;
    if (!_codePattern.hasMatch(code)) {
      error = 'Ingresa los seis dígitos del código.';
      notifyListeners();
      return null;
    }

    verifying = true;
    error = null;
    notifyListeners();
    try {
      final session = await repository.verify(_challenge.id, code);
      _verified = true;
      return session;
    } on SessionConflict catch (pending) {
      if (!_disposed) conflict = pending;
      return null;
    } on ApiException catch (failure) {
      _invalidated = failure.statusCode == 429;
      error = switch (failure.statusCode) {
        400 => 'Revisa el código de verificación e inténtalo de nuevo.',
        401 =>
          isTotp
              ? 'Usa el código actual de Google Authenticator. El anterior puede haber vencido o ya haberse utilizado.'
              : 'El código es incorrecto o la verificación ya no está activa.',
        429 =>
          isTotp
              ? 'Agotaste los intentos. Espera 10 minutos antes de volver a iniciar sesión.'
              : 'Agotaste los intentos. Vuelve a iniciar sesión.',
        _ => failure.message,
      };
      return null;
    } finally {
      verifying = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<AuthSession?> replaceSession() async {
    final pending = conflict;
    if (!canReplace || pending == null) return null;
    replacing = true;
    error = null;
    notifyListeners();
    try {
      final session = await repository.replaceSession(pending.confirmation);
      _verified = true;
      return session;
    } on ApiException catch (failure) {
      _invalidated =
          failure.outcomeUnknown ||
          [400, 401, 403, 409].contains(failure.statusCode);
      error = _invalidated
          ? 'No pudimos completar el cambio de sesión. Vuelve a iniciar sesión para comprobar el acceso.'
          : 'No pudimos cambiar la sesión. Revisa tu conexión e inténtalo de nuevo.';
      return null;
    } finally {
      replacing = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> cancelReplacement() async {
    final pending = conflict;
    if (pending == null || busy || _verified || _disposed || _cancelled) return;
    _cancelled = true;
    cancelling = true;
    notifyListeners();
    try {
      await repository.cancelReplacement(pending.confirmation);
    } on ApiException {
      notice = null;
    } finally {
      _invalidated = true;
      cancelling = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<bool> resend() async {
    if (!canResend) return false;
    resending = true;
    error = null;
    notice = null;
    notifyListeners();
    try {
      _challenge = await repository.resend(_challenge.id);
      notice = 'Enviamos un código nuevo a tu correo.';
      return true;
    } on ApiException catch (failure) {
      _invalidated = failure.statusCode == 400 || failure.statusCode == 401;
      error = switch (failure.statusCode) {
        400 ||
        401 => 'La verificación ya no está activa. Vuelve a iniciar sesión.',
        429 => 'Espera un momento antes de solicitar otro código.',
        _ => failure.message,
      };
      return false;
    } finally {
      resending = false;
      if (!_disposed) notifyListeners();
    }
  }

  void _onTick(Timer timer) {
    if (needsNewLogin) timer.cancel();
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }

  static final _codePattern = RegExp(r'^[0-9]{6}$');
}
