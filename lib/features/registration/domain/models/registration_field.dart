enum RegistrationField {
  name('nombre', 'Nombre'),
  middleName('segundoNombre', 'Segundo nombre'),
  paternalSurname('apellidoPaterno', 'Apellido paterno'),
  maternalSurname('apellidoMaterno', 'Apellido materno'),
  birthDate('fechaNacimiento', 'Fecha de nacimiento'),
  sex('sexo', 'Sexo'),
  curp('curp', 'CURP'),
  rfc('rfc', 'RFC'),
  nationality('nacionalidad', 'Nacionalidad'),
  maritalStatus('estadoCivil', 'Estado civil'),
  email('correo', 'Correo electrónico'),
  mobilePhone('telefonoMovil', 'Teléfono móvil'),
  alternatePhone('telefonoAlternativo', 'Teléfono alternativo'),
  street('domicilio.calle', 'Calle'),
  exteriorNumber('domicilio.numeroExterior', 'Número exterior'),
  interiorNumber('domicilio.numeroInterior', 'Número interior'),
  neighborhood('domicilio.colonia', 'Colonia'),
  municipality('domicilio.municipio', 'Municipio o alcaldía'),
  state('domicilio.estado', 'Estado'),
  postalCode('domicilio.codigoPostal', 'Código postal'),
  country('domicilio.pais', 'País'),
  occupation('ocupacion', 'Ocupación'),
  company('empresa', 'Empresa'),
  monthlyIncome('ingresoMensual', 'Ingreso mensual'),
  password('contrasena', 'Contraseña'),
  passwordConfirmation(null, 'Confirmar contraseña'),
  pin('pin', 'PIN de compras'),
  pinConfirmation(null, 'Confirmar PIN');

  const RegistrationField(this.apiName, this.label);

  final String? apiName;
  final String label;

  int get maxLength => switch (this) {
    name || middleName || paternalSurname || maternalSurname => 50,
    birthDate || mobilePhone || alternatePhone => 10,
    curp => 18,
    rfc => 13,
    sex || maritalStatus || exteriorNumber || interiorNumber => 20,
    nationality || country => 60,
    postalCode => 5,
    company || street => 150,
    monthlyIncome => 16,
    password || passwordConfirmation => 64,
    pin || pinConfirmation => 6,
    _ => 100,
  };

  bool get digitsOnly => switch (this) {
    mobilePhone ||
    alternatePhone ||
    postalCode ||
    pin ||
    pinConfirmation => true,
    _ => false,
  };

  bool get uppercase => this == curp || this == rfc;

  bool get catalog => switch (this) {
    country || state || municipality || nationality || occupation => true,
    _ => false,
  };

  bool get optional =>
      this == middleName || this == alternatePhone || this == interiorNumber;

  bool get secret =>
      this == password ||
      this == passwordConfirmation ||
      this == pin ||
      this == pinConfirmation;

  static RegistrationField? fromApiName(String name) {
    for (final field in values) {
      if (field.apiName == name) return field;
    }
    return null;
  }
}
