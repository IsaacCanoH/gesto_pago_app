import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/network/api_client.dart';
import '../../data/registration_postal_repository.dart';
import '../../data/registration_catalog_repository.dart';
import '../../domain/models/registration_catalog_option.dart';
import '../../domain/models/registration_postal_address.dart';
import '../../domain/validation/registration_address_rules.dart';
import 'registration_form_controller.dart';
import 'registration_options_controller.dart';

class RegistrationAddressController extends ChangeNotifier
    implements RegistrationOptionsController {
  RegistrationAddressController(
    this.repository,
    this.form, {
    required this.catalogs,
  }) {
    _country = form.text(RegistrationField.country);
    form[RegistrationField.country].addListener(_countryChanged);
    form[RegistrationField.postalCode].addListener(_changed);
    _changed();
    unawaited(load(RegistrationField.country));
  }

  final RegistrationCatalogRepository catalogs;
  List<RegistrationCatalogOption> _countries = const [];
  bool _loadingCountries = false;
  String? _countryError;

  final RegistrationPostalRepository repository;
  final RegistrationFormController form;
  RegistrationPostalAddress? _address;
  List<RegistrationCatalogOption> _colonies = const [];
  RegistrationCatalogOption? _selected;
  String? lookupError;
  String _code = '';
  String _country = '';
  bool get isMexico => RegistrationAddressRules.isMexico(_country);
  bool get hasCountry => _country.isNotEmpty;
  bool busy = false;
  bool _disposed = false;
  int _version = 0;
  Timer? _debounce;

  bool get resolved => _address != null && _address!.postalCode == _code;

  void _resetLookup() {
    _version++;
    _debounce?.cancel();
    _address = null;
    _colonies = const [];
    _selected = null;
    lookupError = null;
    busy = false;
  }

  void _clearLocation() {
    for (final field in [
      RegistrationField.state,
      RegistrationField.municipality,
      RegistrationField.neighborhood,
    ]) {
      form.selectCatalog(field, null);
    }
  }

  void _scheduleLookup() {
    if (!isMexico || !RegExp(r'^[0-9]{5}$').hasMatch(_code)) return;
    busy = true;
    _debounce = Timer(
      const Duration(milliseconds: 300),
      () => unawaited(refresh()),
    );
  }

  void _countryChanged() {
    final country = form.text(RegistrationField.country);
    if (_disposed || country == _country) return;
    final hadCountry = _country.isNotEmpty;
    _country = country;
    _resetLookup();
    _clearLocation();
    if (hadCountry) form[RegistrationField.postalCode].clear();
    _code = form.text(RegistrationField.postalCode);
    _scheduleLookup();
    notifyListeners();
  }

  void _changed() {
    final code = form[RegistrationField.postalCode].text;
    if (_disposed || code == _code) return;
    _code = code;
    _resetLookup();
    if (isMexico) {
      _clearLocation();
      _scheduleLookup();
    }
    notifyListeners();
  }

  Future<void> refresh() async {
    if (_disposed || !isMexico || !RegExp(r'^[0-9]{5}$').hasMatch(_code)) {
      return;
    }
    _debounce?.cancel();
    final code = _code;
    final version = ++_version;
    busy = true;
    lookupError = null;
    notifyListeners();
    try {
      final address = await repository.lookup(code);
      if (_disposed || !isMexico || version != _version || code != _code) {
        return;
      }
      _address = address;
      form.selectCatalog(
        RegistrationField.state,
        RegistrationCatalogOption(id: code, name: address.state),
      );
      form.selectCatalog(
        RegistrationField.municipality,
        RegistrationCatalogOption(id: code, name: address.municipality),
      );
      _colonies = List.unmodifiable([
        for (var index = 0; index < address.colonies.length; index++)
          RegistrationCatalogOption(
            id: '$index',
            name: address.colonies[index].name,
          ),
      ]);
      if (_colonies.length == 1) {
        _selected = _colonies.single;
        form.selectCatalog(RegistrationField.neighborhood, _selected);
      }
    } on ApiException catch (failure) {
      if (!_disposed && version == _version) lookupError = failure.message;
    } finally {
      if (!_disposed && version == _version) {
        busy = false;
        notifyListeners();
      }
    }
  }

  @override
  List<RegistrationCatalogOption> options(RegistrationField field) =>
      switch (field) {
        RegistrationField.country => _countries,
        RegistrationField.neighborhood => _colonies,
        _ => const [],
      };
  @override
  bool loading(RegistrationField field) =>
      field == RegistrationField.country ? _loadingCountries : busy;
  @override
  String? error(RegistrationField field) =>
      field == RegistrationField.country ? _countryError : null;
  @override
  bool enabled(RegistrationField field) =>
      field == RegistrationField.country ||
      (field == RegistrationField.neighborhood &&
          isMexico &&
          resolved &&
          !busy);
  @override
  Future<void> load(RegistrationField field) async {
    if (field != RegistrationField.country) {
      await refresh();
      return;
    }
    if (_disposed || _loadingCountries) return;
    _loadingCountries = true;
    _countryError = null;
    notifyListeners();
    try {
      final countries = await catalogs.load(field);
      if (_disposed) return;
      _countries = List.unmodifiable(countries);
      if (_countries.isEmpty) {
        throw const ApiException(
          'El país del domicilio no está disponible. Intenta de nuevo.',
        );
      }
    } on ApiException catch (failure) {
      if (!_disposed) _countryError = failure.message;
    } finally {
      if (!_disposed) {
        _loadingCountries = false;
        notifyListeners();
      }
    }
  }

  @override
  Future<void> select(
    RegistrationField field,
    RegistrationCatalogOption option,
  ) async {
    if (_disposed || !enabled(field)) return;
    final matches = options(field)
        .where((entry) => entry.id == option.id && entry.name == option.name);
    if (matches.isEmpty) return;
    form.selectCatalog(field, matches.single);
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _version++;
    _debounce?.cancel();
    form[RegistrationField.country].removeListener(_countryChanged);
    form[RegistrationField.postalCode].removeListener(_changed);
    super.dispose();
  }
}
