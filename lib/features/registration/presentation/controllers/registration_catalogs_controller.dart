import 'package:flutter/foundation.dart';

import '../../../../core/network/api_client.dart';
import '../../data/registration_catalog_repository.dart';
import '../../domain/models/registration_catalog_option.dart';
import '../../domain/models/registration_field.dart';
import 'registration_options_controller.dart';

class RegistrationCatalogsController extends ChangeNotifier
    implements RegistrationOptionsController {
  RegistrationCatalogsController(this.repository, {required this.onSelected});
  final RegistrationCatalogRepository repository;
  final void Function(RegistrationField, RegistrationCatalogOption?) onSelected;
  final _options = <RegistrationField, List<RegistrationCatalogOption>>{};
  final _selections = <RegistrationField, RegistrationCatalogOption>{};
  final _loading = <RegistrationField>{};
  final _errors = <RegistrationField, String>{};
  bool _disposed = false;

  @override
  List<RegistrationCatalogOption> options(RegistrationField field) =>
      _options[field] ?? const [];
  RegistrationCatalogOption? selected(RegistrationField field) =>
      _selections[field];
  @override
  bool loading(RegistrationField field) => _loading.contains(field);
  @override
  String? error(RegistrationField field) => _errors[field];
  @override
  bool enabled(RegistrationField field) =>
      field == RegistrationField.nationality ||
      field == RegistrationField.occupation;

  Future<void> initialize() => Future.wait([
    load(RegistrationField.nationality),
    load(RegistrationField.occupation),
  ]);

  @override
  Future<void> select(
    RegistrationField field,
    RegistrationCatalogOption option,
  ) async {
    if (_disposed || !enabled(field)) return;
    final matches = options(field)
        .where((entry) => entry.id == option.id && entry.name == option.name);
    if (matches.isEmpty) return;
    _selections[field] = matches.first;
    onSelected(field, matches.first);
    notifyListeners();
  }

  @override
  Future<void> load(RegistrationField field) async {
    if (_disposed || !enabled(field) || loading(field)) return;
    _loading.add(field);
    _errors.remove(field);
    notifyListeners();
    try {
      final result = await repository.load(field);
      if (_disposed) return;
      _options[field] = result;
    } on ApiException catch (failure) {
      if (!_disposed) _errors[field] = failure.message;
    } finally {
      if (!_disposed) {
        _loading.remove(field);
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
