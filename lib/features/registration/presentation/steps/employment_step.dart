import 'package:flutter/material.dart';

import '../controllers/registration_form_controller.dart';
import '../widgets/registration_fields.dart';
import '../widgets/registration_catalog_select.dart';
import '../controllers/registration_catalogs_controller.dart';

class EmploymentStep extends StatelessWidget {
  const EmploymentStep({super.key, required this.form, required this.catalogs});

  final RegistrationFormController form;
  final RegistrationCatalogsController catalogs;

  @override
  Widget build(BuildContext context) => RegistrationFieldList(
    desktopGroups: const [
      [0, 1],
      [2],
    ],
    children: [
      RegistrationCatalogSelect(
        form: form,
        catalogs: catalogs,
        field: RegistrationField.occupation,
        label: 'Ocupación',
      ),
      RegistrationTextField(
        form: form,
        field: RegistrationField.company,
        label: 'Empresa',
        hint: 'Nombre de la empresa',
        capitalization: TextCapitalization.words,
        autofillHints: const [AutofillHints.organizationName],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RegistrationTextField(
            form: form,
            field: RegistrationField.monthlyIncome,
            label: 'Ingreso mensual',
            hint: '0.00',
            prefixText: '\$ ',
            suffixText: 'MXN',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const RegistrationHelp('Ingresa un importe mayor a cero.'),
        ],
      ),
    ],
  );
}
