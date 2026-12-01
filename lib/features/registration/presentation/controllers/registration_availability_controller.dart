import 'package:flutter/foundation.dart';

import '../../../../core/network/api_client.dart';
import '../../data/registration_availability_repository.dart';
import '../../domain/models/registration_field.dart';

class RegistrationAvailabilityController extends ChangeNotifier {
  RegistrationAvailabilityController(
    this.repository, {
    required this.readValues,
    required this.localError,
  });

  static const fields = {
    RegistrationField.email,
    RegistrationField.curp,
    RegistrationField.rfc,
  };
  final RegistrationAvailabilityRepository repository;
  final Map<RegistrationField, String> Function() readValues;
  final String? Function(RegistrationField) localError;
  final _entries = <RegistrationField, _AvailabilityCheck>{};
  bool _disposed = false;

  String _value(RegistrationField field) {
    final value = (readValues()[field] ?? '').trim();
    return field == RegistrationField.email
        ? value.toLowerCase()
        : value.toUpperCase();
  }

  bool checking(RegistrationField field) => _entries[field]?.busy ?? false;
  String? error(RegistrationField field) => _entries[field]?.error;

  void invalidate(RegistrationField field) {
    final entry = _entries[field];
    if (entry == null || entry.value == _value(field)) return;
    _entries.remove(field);
    notifyListeners();
  }

  Future<void> check(RegistrationField field) async {
    if (_disposed || !fields.contains(field) || localError(field) != null) {
      return;
    }
    final value = _value(field);
    final previous = _entries[field];
    if (previous?.value == value) {
      if (previous!.busy) return previous.pending;
      if (previous.available != null) return;
    }
    final entry = _AvailabilityCheck(value);
    _entries[field] = entry;
    entry.pending = _lookup(field, entry);
    await entry.pending;
  }

  Future<void> _lookup(
    RegistrationField field,
    _AvailabilityCheck entry,
  ) async {
    notifyListeners();
    try {
      final available = await repository.available(field, entry.value);
      if (!_current(field, entry)) return;
      entry.available = available;
      entry.error = available
          ? null
          : switch (field) {
              RegistrationField.email => 'Este correo ya está registrado.',
              RegistrationField.curp => 'Esta CURP ya está registrada.',
              RegistrationField.rfc => 'Este RFC ya está registrado.',
              _ => null,
            };
    } on ApiException catch (failure) {
      if (!_current(field, entry)) return;
      entry.error = failure.statusCode == 429
          ? failure.message
          : 'No pudimos verificar este dato. Intenta de nuevo.';
    } finally {
      if (_current(field, entry)) {
        entry.busy = false;
        notifyListeners();
      }
    }
  }

  bool _current(RegistrationField field, _AvailabilityCheck entry) =>
      !_disposed &&
      identical(_entries[field], entry) &&
      entry.value == _value(field);

  Future<bool> verify(Iterable<RegistrationField> selected) async {
    final required = selected.where(fields.contains).toList();
    await Future.wait(required.map(check));
    return !_disposed &&
        required.every((field) {
          final entry = _entries[field];
          return entry != null &&
              entry.value == _value(field) &&
              entry.available == true &&
              !entry.busy;
        });
  }

  @override
  void dispose() {
    _disposed = true;
    _entries.clear();
    super.dispose();
  }
}

class _AvailabilityCheck {
  _AvailabilityCheck(this.value);
  final String value;
  bool busy = true;
  bool? available;
  String? error;
  Future<void>? pending;
}
