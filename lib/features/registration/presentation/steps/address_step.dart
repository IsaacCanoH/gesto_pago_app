import 'package:flutter/material.dart';

import '../controllers/registration_catalogs_controller.dart';
import '../controllers/registration_form_controller.dart';
import '../widgets/registration_catalog_select.dart';
import '../widgets/registration_fields.dart';

class AddressStep extends StatelessWidget {
  const AddressStep({super.key, required this.form, required this.catalogs});

  final RegistrationFormController form;
  final RegistrationCatalogsController catalogs;

  @override
  Widget build(BuildContext context) => RegistrationFieldList(
    desktopGroups: const [
      [0],
      [1, 2],
      [3],
      [4],
      [5, 6],
      [7],
    ],
    children: [
      RegistrationCatalogSelect(
        inlineLabel: true,
        form: form,
        catalogs: catalogs,
        field: RegistrationField.country,
        label: 'País',
      ),
      RegistrationCatalogSelect(
        inlineLabel: true,
        form: form,
        catalogs: catalogs,
        field: RegistrationField.state,
        label: 'Estado',
      ),
      RegistrationCatalogSelect(
        inlineLabel: true,
        form: form,
        catalogs: catalogs,
        field: RegistrationField.municipality,
        label: 'Municipio o alcaldía',
      ),
      RegistrationTextField(
        inlineLabel: true,
        form: form,
        field: RegistrationField.street,
        label: 'Calle',
        hint: 'Nombre de la calle',
        capitalization: TextCapitalization.words,
        autofillHints: const [AutofillHints.streetAddressLine1],
      ),
      RegistrationFieldPair(
        maxWidth: 392,
        firstFlex: 4,
        secondFlex: 6,
        first: RegistrationTextField(
          inlineLabel: true,
          form: form,
          field: RegistrationField.exteriorNumber,
          label: 'Número exterior',
          hint: 'Núm.',
        ),
        second: RegistrationTextField(
          inlineLabel: true,
          form: form,
          field: RegistrationField.interiorNumber,
          label: 'Número interior (opcional)',
          hint: 'Núm.',
        ),
      ),
      RegistrationTextField(
        inlineLabel: true,
        form: form,
        field: RegistrationField.neighborhood,
        label: 'Colonia',
        hint: 'Tu colonia',
        capitalization: TextCapitalization.words,
      ),
      RegistrationTextField(
        inlineLabel: true,
        form: form,
        field: RegistrationField.postalCode,
        label: 'Código postal',
        hint: '5 dígitos',
        keyboardType: TextInputType.number,
        autofillHints: const [AutofillHints.postalCode],
      ),
      const RegistrationHelp(
        'Selecciona el país, después el estado y el municipio o alcaldía.',
      ),
    ],
  );
}
