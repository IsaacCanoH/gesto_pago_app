import 'package:flutter/material.dart';

import '../controllers/registration_form_controller.dart';
import '../widgets/registration_fields.dart';
import '../widgets/registration_catalog_select.dart';
import '../controllers/registration_catalogs_controller.dart';

class IdentityStep extends StatelessWidget {
  const IdentityStep({super.key, required this.form, required this.catalogs});

  final RegistrationFormController form;
  final RegistrationCatalogsController catalogs;

  @override
  Widget build(BuildContext context) => RegistrationFieldList(
    desktopGroups: const [
      [0, 1],
      [2, 3],
    ],
    children: [
      RegistrationTextField(
        form: form,
        field: RegistrationField.curp,
        label: 'CURP',
        hint: '18 caracteres',
        capitalization: TextCapitalization.characters,
      ),
      RegistrationTextField(
        form: form,
        field: RegistrationField.rfc,
        label: 'RFC',
        hint: '13 caracteres',
        capitalization: TextCapitalization.characters,
      ),
      RegistrationCatalogSelect(
        form: form,
        catalogs: catalogs,
        field: RegistrationField.nationality,
        label: 'Nacionalidad',
      ),
      RegistrationSelect(
        form: form,
        field: RegistrationField.maritalStatus,
        label: 'Estado civil',
        options: const [
          'Soltero/a',
          'Casado/a',
          'Unión libre',
          'Divorciado/a',
          'Viudo/a',
        ],
      ),
    ],
  );
}
