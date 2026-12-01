import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../../core/network/api_client.dart';
import '../../data/registration_email_repository.dart';

class RegistrationEmailController extends ChangeNotifier {
  RegistrationEmailController(
    this.repository,
    this.email, {
    required this.onVerified,
  }) {
    _value = email.text.trim().toLowerCase();
    email.addListener(_changed);
  }
  final RegistrationEmailRepository repository;
  final TextEditingController email;
  final void Function(String?) onVerified;
  late String _value;
  int _version = 0;
  bool _disposed = false;
  bool busy = false;
  String? error;
  RegistrationEmailChallenge? challenge;
  DateTime? _verifiedUntil;
  Timer? _timer;
  bool get verified => _verifiedUntil?.isAfter(DateTime.now()) == true;
  int get resendSeconds => challenge == null
      ? 0
      : (challenge!.resendAt.difference(DateTime.now()).inMilliseconds / 1000)
            .ceil()
            .clamp(0, 60);

  void _changed() {
    final value = email.text.trim().toLowerCase();
    if (_value == value) return;
    _value = value;
    invalidate();
  }

  void invalidate() {
    _version++;
    busy = false;
    error = null;
    challenge = null;
    _verifiedUntil = null;
    _timer?.cancel();
    onVerified(null);
    notifyListeners();
  }

  void requireVerification() {
    error = 'Verifica tu correo para continuar.';
    notifyListeners();
  }

  Future<bool> send() async {
    if (_disposed || busy || resendSeconds > 0) return false;
    final version = _version;
    busy = true;
    error = null;
    notifyListeners();
    try {
      final next = await repository.request(_value);
      if (_disposed || version != _version) return false;
      challenge = next;
      _verifiedUntil = null;
      onVerified(null);
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (_disposed) return;
        if (resendSeconds == 0) _timer?.cancel();
        notifyListeners();
      });
      return true;
    } on ApiException catch (failure) {
      if (!_disposed && version == _version) {
        error = failure.serverMessage ?? failure.message;
      }
      return false;
    } finally {
      if (!_disposed && version == _version) {
        busy = false;
        notifyListeners();
      }
    }
  }

  Future<bool> confirm(String code) async {
    if (_disposed ||
        busy ||
        verified ||
        challenge == null ||
        !RegExp(r'^[0-9]{6}$').hasMatch(code)) {
      return false;
    }
    final version = _version;
    final current = challenge!;
    busy = true;
    error = null;
    notifyListeners();
    try {
      final expiry = await repository.confirm(current.id, code);
      if (_disposed || version != _version) return false;
      _verifiedUntil = expiry;
      _timer?.cancel();
      onVerified(current.id);
      return true;
    } on ApiException catch (failure) {
      if (!_disposed && version == _version) {
        error = failure.serverMessage ?? failure.message;
      }
      return false;
    } finally {
      if (!_disposed && version == _version) {
        busy = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    email.removeListener(_changed);
    super.dispose();
  }
}
