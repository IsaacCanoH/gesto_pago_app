import 'package:gesto_pago_app/features/registration/domain/models/registration_catalog_option.dart';
import 'package:gesto_pago_app/features/registration/presentation/controllers/registration_form_controller.dart';

Map<RegistrationField, String> validRegistration() => {
  RegistrationField.name: 'Mariana',
  RegistrationField.middleName: '',
  RegistrationField.paternalSurname: 'López',
  RegistrationField.maternalSurname: 'Herrera',
  RegistrationField.birthDate: '15/11/1998',
  RegistrationField.sex: 'Mujer',
  RegistrationField.curp: 'LOHM981115MDFPRR01',
  RegistrationField.rfc: 'LOHM981115AB1',
  RegistrationField.nationality: 'Mexicana',
  RegistrationField.maritalStatus: 'Soltero/a',
  RegistrationField.email: 'mariana@gmail.com',
  RegistrationField.mobilePhone: '5512345678',
  RegistrationField.alternatePhone: '',
  RegistrationField.street: 'Reforma',
  RegistrationField.exteriorNumber: '123',
  RegistrationField.interiorNumber: '',
  RegistrationField.neighborhood: 'Centro',
  RegistrationField.municipality: 'Cuauhtémoc',
  RegistrationField.state: 'Ciudad de México',
  RegistrationField.postalCode: '06000',
  RegistrationField.country: 'México',
  RegistrationField.occupation: 'Asesor y analista en finanzas',
  RegistrationField.company: 'Servicios SA',
  RegistrationField.monthlyIncome: '18000.50',
  RegistrationField.password: ' Abcd1! ',
  RegistrationField.passwordConfirmation: ' Abcd1! ',
  RegistrationField.pin: '012345',
  RegistrationField.pinConfirmation: '012345',
};

void seedRegistrationForm(RegistrationFormController form) {
  final values = validRegistration();
  values.forEach((field, value) => form[field].text = value);
  const ids = {
    RegistrationField.country: 'MX',
    RegistrationField.state: 'MX-09',
    RegistrationField.municipality: 'MX-09015',
    RegistrationField.nationality: 'MX',
    RegistrationField.occupation: '2122',
  };
  for (final entry in ids.entries) {
    form.selectCatalog(
      entry.key,
      RegistrationCatalogOption(id: entry.value, name: values[entry.key]!),
    );
  }
}
