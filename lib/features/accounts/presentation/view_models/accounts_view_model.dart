import 'package:flutter/foundation.dart';

import '../../../../core/network/api_client.dart';
import '../../data/accounts_repository.dart';
import '../../data/models/managed_account.dart';

class AccountsViewModel extends ChangeNotifier {
  AccountsViewModel(this.repository, this.token);

  final AccountsRepository repository;
  final String token;

  List<ManagedAccount> accounts = const [];
  ApiException? error;
  bool loading = false;
  bool _disposed = false;

  bool get busy => loading;
  bool get sessionExpired => error?.statusCode == 401;

  Future<void> load() async {
    if (busy || _disposed) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await repository.load(token);
      if (!_disposed) accounts = result;
    } on ApiException catch (failure) {
      error = failure;
    } finally {
      loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
