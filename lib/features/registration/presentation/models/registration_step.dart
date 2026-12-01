import '../../domain/models/registration_field.dart';

enum RegistrationStep {
  personal(
    'Datos personales',
    'Escribe tus datos como aparecen en tu identificación.',
    [
      RegistrationField.name,
      RegistrationField.middleName,
      RegistrationField.paternalSurname,
      RegistrationField.maternalSurname,
      RegistrationField.birthDate,
      RegistrationField.sex,
    ],
  ),
  identity('Identificación', 'Completa tus datos de identificación.', [
    RegistrationField.curp,
    RegistrationField.rfc,
    RegistrationField.nationality,
    RegistrationField.maritalStatus,
  ]),
  contact(
    'Contacto',
    'Recibirás los comprobantes de tus pagos en este correo.',
    [
      RegistrationField.email,
      RegistrationField.mobilePhone,
      RegistrationField.alternatePhone,
    ],
  ),
  address('Dirección', 'Completa tu domicilio con el código postal.', [
    RegistrationField.country,
    RegistrationField.postalCode,
    RegistrationField.state,
    RegistrationField.municipality,
    RegistrationField.neighborhood,
    RegistrationField.street,
    RegistrationField.exteriorNumber,
    RegistrationField.interiorNumber,
  ]),
  employment('Actividad económica', 'Completa tu información laboral.', [
    RegistrationField.occupation,
    RegistrationField.company,
    RegistrationField.monthlyIncome,
  ]),
  security('Seguridad', 'Crea una contraseña segura para tu cuenta.', [
    RegistrationField.password,
    RegistrationField.passwordConfirmation,
  ]),
  review(
    'Revisa tus datos',
    'Puedes editar cada sección antes de crear tu cuenta.',
    [],
  );

  const RegistrationStep(this.title, this.subtitle, this.fields);

  final String title;
  final String subtitle;
  final List<RegistrationField> fields;

  static RegistrationStep forField(RegistrationField field) =>
      values.firstWhere((step) => step.fields.contains(field));
}
