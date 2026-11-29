class RegistrationCatalogOption {
  RegistrationCatalogOption({
    required this.id,
    required this.name,
    this.parentId,
    this.description,
  }) : _searchText = _normalize('$name ${description ?? ''}');

  factory RegistrationCatalogOption.fromJson(Object? value) {
    if (value is! Map<String, dynamic> ||
        value['id'] is! String ||
        value['nombre'] is! String) {
      throw const FormatException('Opción de catálogo inválida');
    }
    final id = (value['id'] as String).trim();
    final name = (value['nombre'] as String).trim();
    final parent = value['idPais'] ?? value['idEstado'];
    final description = value['descripcion'];
    if (id.isEmpty ||
        name.isEmpty ||
        (parent != null && parent is! String) ||
        (description != null && description is! String)) {
      throw const FormatException('Opción de catálogo inválida');
    }
    return RegistrationCatalogOption(
      id: id,
      name: name,
      parentId: parent as String?,
      description: description as String?,
    );
  }

  final String id;
  final String name;
  final String? parentId;
  final String? description;
  final String _searchText;

  bool matches(String query) =>
      _normalize(query).split(RegExp(r'\s+')).every(_searchText.contains);

  static String _normalize(String text) {
    const accents = {
      'á': 'a',
      'é': 'e',
      'í': 'i',
      'ó': 'o',
      'ú': 'u',
      'ü': 'u',
      'ñ': 'n',
    };
    return text.trim().toLowerCase().replaceAllMapped(
      RegExp('[áéíóúüñ]'),
      (match) => accents[match[0]]!,
    );
  }
}
