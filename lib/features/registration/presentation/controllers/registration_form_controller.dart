import 'package:flutter/material.dart';

import 'registration_input_formatter.dart';

import '../../data/models/client_registration_request.dart';
import '../../domain/models/registration_field.dart';
import '../../domain/models/registration_catalog_option.dart';
import '../../domain/validation/registration_validator.dart';

export '../../domain/models/registration_field.dart';

class RegistrationFormController extends ChangeNotifier {
  RegistrationFormController({RegistrationValidator? validator})
    : _validator = validator ?? RegistrationValidator() {
    for (final field in RegistrationField.values) {
      _lastText[field] = this[field].text;
      this[field].addListener(() => _changed(field));
      _focusNodes[field]!.addListener(() => _focusChanged(field));
    }
  }

  final RegistrationValidator _validator;
  final _inputErrors = <RegistrationField, String>{};
  bool _disposed = false;
  late final _formatters = {
    for (final field in RegistrationField.values)
      field: RegistrationInputFormatter(
        field,
        onError: (error) => _inputError(field, error),
      ),
  };

  RegistrationInputFormatter inputFormatter(RegistrationField field) =>
      _formatters[field]!;

  void _inputError(RegistrationField field, String? error) {
    if (_disposed || _inputErrors[field] == error) return;
    if (error == null) {
      _inputErrors.remove(field);
    } else {
      _inputErrors[field] = error;
    }
    notifyListeners();
  }

  void _focusChanged(RegistrationField field) {
    if (_disposed || focusNode(field).hasFocus) return;
    if (text(field).isNotEmpty || _validated.contains(field)) validate([field]);
  }

  final _catalogSelections = <RegistrationField, RegistrationCatalogOption>{};
  final _controllers = {
    for (final field in RegistrationField.values)
      field: TextEditingController(),
  };
  final _keys = {
    for (final field in RegistrationField.values) field: GlobalKey(),
  };
  final _focusNodes = {
    for (final field in RegistrationField.values) field: FocusNode(),
  };
  final _errors = <RegistrationField, String>{};
  final _serverErrors = <RegistrationField, String>{};
  final _lastText = <RegistrationField, String>{};
  final _validated = <RegistrationField>{};

  TextEditingController operator [](RegistrationField field) =>
      _controllers[field]!;
  GlobalKey key(RegistrationField field) => _keys[field]!;
  FocusNode focusNode(RegistrationField field) => _focusNodes[field]!;
  String? error(RegistrationField field) =>
      _inputErrors[field] ?? _errors[field];
  String text(RegistrationField field) => this[field].text.trim();

  String joined(Iterable<RegistrationField> fields, {String separator = ' '}) =>
      fields.map(text).where((value) => value.isNotEmpty).join(separator);

  Map<RegistrationField, String> get values => {
    for (final field in RegistrationField.values) field: this[field].text,
  };

  ClientRegistrationRequest get request => ClientRegistrationRequest(values);

  void selectCatalog(
    RegistrationField field,
    RegistrationCatalogOption? option,
  ) {
    if (!field.catalog) throw ArgumentError('El campo no es un catálogo');
    if (option == null) {
      _catalogSelections.remove(field);
    } else {
      _catalogSelections[field] = option;
    }
    this[field].text = option?.name ?? '';
    if (_validated.contains(field)) validate([field]);
  }

  String? _validate(
    RegistrationField field,
    Map<RegistrationField, String> snapshot,
  ) {
    if (field.catalog &&
        (_catalogSelections[field] == null ||
            _catalogSelections[field]!.name != snapshot[field]?.trim())) {
      return 'Selecciona ${field.label.toLowerCase()} de la lista.';
    }
    return _validator.validate(field, snapshot);
  }

  void _changed(RegistrationField field) {
    final text = this[field].text;
    if (_lastText[field] == text) return;
    _lastText[field] = text;
    final clearedInputError = _inputErrors.remove(field) != null;
    final invalidated =
        _catalogSelections[field] != null &&
        _catalogSelections[field]!.name != text.trim();
    if (invalidated) _catalogSelections.remove(field);
    _serverErrors.remove(field);
    final snapshot = values;
    final affected = {
      field,
      if (field == RegistrationField.password)
        RegistrationField.passwordConfirmation,
      if (field == RegistrationField.pin) RegistrationField.pinConfirmation,
    };
    var changed = invalidated || clearedInputError;
    for (final item in affected) {
      if (!_validated.contains(item)) continue;
      final before = _errors[item];
      final message = _serverErrors[item] ?? _validate(item, snapshot);
      if (message == null) {
        _errors.remove(item);
      } else {
        _errors[item] = message;
      }
      changed = changed || before != message;
    }
    if (changed) notifyListeners();
  }

  bool validate(Iterable<RegistrationField> fields) {
    final snapshot = values;
    for (final field in fields) {
      _inputErrors.remove(field);
      _validated.add(field);
      final message = _serverErrors[field] ?? _validate(field, snapshot);
      if (message == null) {
        _errors.remove(field);
      } else {
        _errors[field] = message;
      }
    }
    notifyListeners();
    return fields.every((field) => !_errors.containsKey(field));
  }

  void applyServerErrors(Map<RegistrationField, String> errors) {
    _validated.addAll(errors.keys);
    _serverErrors.addAll(errors);
    _errors.addAll(errors);
    notifyListeners();
  }

  RegistrationField? firstError(Iterable<RegistrationField> fields) {
    for (final field in fields) {
      if (_errors.containsKey(field)) return field;
    }
    return null;
  }

  void clearSecrets() {
    for (final field in RegistrationField.values.where(
      (field) => field.secret,
    )) {
      this[field].clear();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    for (final node in _focusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }
}
