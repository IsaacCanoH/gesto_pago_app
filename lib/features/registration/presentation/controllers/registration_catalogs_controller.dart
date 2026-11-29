import 'package:flutter/foundation.dart';

import '../../../../core/network/api_client.dart';
import '../../data/registration_catalog_repository.dart';
import '../../domain/models/registration_catalog_option.dart';
import '../../domain/models/registration_field.dart';

class RegistrationCatalogsController extends ChangeNotifier {
  RegistrationCatalogsController(this.repository, {required this.onSelected});

  final RegistrationCatalogRepository repository;
  final void Function(RegistrationField, RegistrationCatalogOption?) onSelected;
  final _options = <RegistrationField, List<RegistrationCatalogOption>>{};
  final _selections = <RegistrationField, RegistrationCatalogOption>{};
  final _loading = <RegistrationField>{};
  final _errors = <RegistrationField, String>{};
  final _versions = <RegistrationField, int>{};
  final _defaultsApplied = <RegistrationField>{};
  bool _disposed = false;

  List<RegistrationCatalogOption> options(RegistrationField field) =>
      _options[field] ?? const [];
  RegistrationCatalogOption? selected(RegistrationField field) =>
      _selections[field];
  bool loading(RegistrationField field) => _loading.contains(field);
  String? error(RegistrationField field) => _errors[field];
  bool enabled(RegistrationField field) => switch (field) {
    RegistrationField.state => selected(RegistrationField.country) != null,
    RegistrationField.municipality => selected(RegistrationField.state) != null,
    _ => true,
  };

  Future<void> initialize() => Future.wait([
    load(RegistrationField.country),
    load(RegistrationField.nationality),
    load(RegistrationField.occupation),
  ]);

  Future<void> select(
    RegistrationField field,
    RegistrationCatalogOption option,
  ) async {
    if (_disposed || !enabled(field)) return;
    final current = options(field).where((entry) => entry.id == option.id);
    if (current.isEmpty || current.first.name != option.name) return;
    final same = selected(field)?.id == option.id;
    _selections[field] = current.first;
    onSelected(field, current.first);
    if (!same && field == RegistrationField.country) {
      _clear(RegistrationField.state);
      _clear(RegistrationField.municipality);
    } else if (!same && field == RegistrationField.state) {
      _clear(RegistrationField.municipality);
    }
    notifyListeners();
    if (!same && field == RegistrationField.country) {
      await load(RegistrationField.state);
    } else if (!same && field == RegistrationField.state) {
      await load(RegistrationField.municipality);
    }
  }

  Future<void> load(RegistrationField field) async {
    if (_disposed || !enabled(field) || loading(field)) return;
    final parent = switch (field) {
      RegistrationField.state => selected(RegistrationField.country)?.id,
      RegistrationField.municipality => selected(RegistrationField.state)?.id,
      _ => null,
    };
    final version = (_versions[field] ?? 0) + 1;
    _versions[field] = version;
    _loading.add(field);
    _errors.remove(field);
    notifyListeners();
    try {
      final result = await repository.load(field, parentId: parent);
      if (_disposed || _versions[field] != version) return;
      _options[field] = result;
      _loading.remove(field);
      notifyListeners();
      if ((field == RegistrationField.country ||
              field == RegistrationField.nationality) &&
          _defaultsApplied.add(field) &&
          selected(field) == null) {
        final defaults = result.where((option) => option.id == 'MX');
        if (defaults.isNotEmpty) await select(field, defaults.first);
      }
    } on ApiException catch (failure) {
      if (!_disposed && _versions[field] == version) {
        _errors[field] = failure.message;
      }
    } catch (_) {
      if (!_disposed && _versions[field] == version) {
        _errors[field] = 'No pudimos cargar el catálogo. Intenta de nuevo.';
      }
    } finally {
      if (!_disposed && _versions[field] == version) {
        _loading.remove(field);
        notifyListeners();
      }
    }
  }

  void _clear(RegistrationField field) {
    _versions[field] = (_versions[field] ?? 0) + 1;
    _options.remove(field);
    _selections.remove(field);
    _loading.remove(field);
    _errors.remove(field);
    onSelected(field, null);
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
