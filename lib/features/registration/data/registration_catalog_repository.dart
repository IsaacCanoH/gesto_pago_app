import '../../../core/network/api_client.dart';
import '../domain/models/registration_catalog_option.dart';
import '../domain/models/registration_field.dart';

class RegistrationCatalogRepository {
  RegistrationCatalogRepository(this.client);

  final ApiClient client;
  final _cache = <String, List<RegistrationCatalogOption>>{};
  final _pending = <String, Future<List<RegistrationCatalogOption>>>{};

  Future<List<RegistrationCatalogOption>> load(
    RegistrationField field, {
    String? parentId,
  }) {
    final path = switch (field) {
      RegistrationField.country => 'catalogos/paises',
      RegistrationField.nationality => 'catalogos/nacionalidades',
      RegistrationField.occupation => 'catalogos/ocupaciones',
      RegistrationField.state when parentId != null =>
        'catalogos/paises/${Uri.encodeComponent(parentId)}/estados',
      RegistrationField.municipality when parentId != null =>
        'catalogos/estados/${Uri.encodeComponent(parentId)}/municipios',
      _ => throw ArgumentError('Catálogo o identificador requerido'),
    };
    final cached = _cache[path];
    if (cached != null) return Future.value(cached);
    return _pending.putIfAbsent(path, () => _fetch(path, parentId));
  }

  Future<List<RegistrationCatalogOption>> _fetch(
    String path,
    String? parentId,
  ) async {
    try {
      final response = await client.getPublic(path);
      final data = response['datos'];
      if (response['codigo'] != 0 || data is! List) {
        throw const FormatException();
      }
      final options = data.map(RegistrationCatalogOption.fromJson).toList();
      if (options.map((option) => option.id).toSet().length != options.length ||
          options.any(
            (option) => parentId != null && option.parentId != parentId,
          )) {
        throw const FormatException();
      }
      return _cache[path] = List.unmodifiable(options);
    } on FormatException {
      throw const ApiException(
        'No pudimos leer el catálogo. Intenta de nuevo.',
      );
    } on ApiException catch (failure) {
      if (failure.statusCode == null) rethrow;
      throw const ApiException(
        'No pudimos cargar el catálogo. Intenta de nuevo.',
      );
    } finally {
      _pending.remove(path);
    }
  }
}
