import 'package:flutter/foundation.dart';

import '../../../../core/network/api_client.dart';
import '../../data/auth_repository.dart';
import '../../data/models/auth_challenge.dart';

class LoginViewModel extends ChangeNotifier {
  LoginViewModel(this.repository);
  final AuthRepository repository;
  bool busy = false;
  String? error;
  bool _disposed = false;
  int _revision = 0;

  void credentialsChanged() {
    _revision++;
    if (_disposed || error == null) return;
    error = null;
    notifyListeners();
  }

  Future<AuthChallenge?> signIn(String email, String password) async {
    if (busy) return null;
    final revision = _revision;
    busy = true;
    error = null;
    notifyListeners();
    try {
      final challenge = await repository.signIn(email.trim(), password);
      return !_disposed && revision == _revision ? challenge : null;
    } on ApiException catch (exception) {
      if (!_disposed && revision == _revision) error = exception.message;
      return null;
    } finally {
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
