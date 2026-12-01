class RegistrationPostalAddress {
  RegistrationPostalAddress({
    required this.postalCode,
    required this.country,
    required this.state,
    required this.municipality,
    required List<RegistrationPostalColony> colonies,
  }) : colonies = List.unmodifiable(colonies);

  factory RegistrationPostalAddress.fromJson(
    Object? value,
    String expectedCode,
  ) {
    if (value is! Map<String, dynamic> ||
        value['codigoPostal'] != expectedCode ||
        value['pais'] != 'México' ||
        !_validName(value['estado']) ||
        !_validName(value['municipio']) ||
        value['colonias'] is! List) {
      throw const FormatException('Dirección postal inválida');
    }
    final raw = value['colonias'] as List;
    if (raw.isEmpty || raw.length > 1000) throw const FormatException();
    final colonies = raw.map((entry) {
      if (entry is! Map<String, dynamic> ||
          !_validName(entry['nombre']) ||
          entry['ciudad'] is! String ||
          (entry['ciudad'] as String).length > 150) {
        throw const FormatException('Colonia inválida');
      }
      return RegistrationPostalColony(
        entry['nombre'] as String,
        entry['ciudad'] as String,
      );
    }).toList();
    if (colonies.map((entry) => (entry.name, entry.city)).toSet().length !=
        colonies.length) {
      throw const FormatException('Colonias repetidas');
    }
    return RegistrationPostalAddress(
      postalCode: expectedCode,
      country: 'México',
      state: value['estado'] as String,
      municipality: value['municipio'] as String,
      colonies: colonies,
    );
  }

  final String postalCode;
  final String country;
  final String state;
  final String municipality;
  final List<RegistrationPostalColony> colonies;

  static bool _validName(Object? value) =>
      value is String && value.trim().isNotEmpty && value.length <= 100;
}

class RegistrationPostalColony {
  const RegistrationPostalColony(this.name, this.city);
  final String name;
  final String city;
}
