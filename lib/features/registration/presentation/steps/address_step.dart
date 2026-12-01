import 'package:flutter/material.dart';

import '../../../../core/ui/app_widgets.dart';
import '../controllers/registration_address_controller.dart';
import '../controllers/registration_form_controller.dart';
import '../widgets/registration_catalog_select.dart';
import '../widgets/registration_fields.dart';

class AddressStep extends StatelessWidget {
  const AddressStep({super.key, required this.form, required this.address});
  final RegistrationFormController form;
  final RegistrationAddressController address;

  @override
  Widget build(BuildContext context) => RegistrationFieldList(
    desktopGroups: const [
      [0, 1],
      [2, 3],
      [4, 5],
      [6],
      [7],
    ],
    children: [
      RegistrationCatalogSelect(
        inlineLabel: true,
        form: form,
        catalogs: address,
        field: RegistrationField.country,
        label: 'País',
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RegistrationTextField(
            inlineLabel: true,
            form: form,
            field: RegistrationField.postalCode,
            label: 'Código postal',
            enabled: address.hasCountry,
            hint: address.isMexico ? '5 dígitos' : 'Código postal',
            keyboardType: address.isMexico
                ? TextInputType.number
                : TextInputType.text,
            autofillHints: const [AutofillHints.postalCode],
          ),
          if (address.busy)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  SizedBox.square(
                    dimension: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 8),
                  Flexible(child: Text('Consultando código postal…')),
                ],
              ),
            ),
          if (address.lookupError case final message?) ...[
            FieldError(message),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: address.refresh,
                child: const Text('Reintentar consulta'),
              ),
            ),
          ],
        ],
      ),
      RegistrationTextField(
        inlineLabel: true,
        form: form,
        field: RegistrationField.state,
        label: 'Estado',
        hint: address.isMexico
            ? 'Se completa con el código postal'
            : 'Ingresa el estado',
        readOnly: address.isMexico,
        enabled: address.hasCountry,
      ),
      RegistrationTextField(
        inlineLabel: true,
        form: form,
        field: RegistrationField.municipality,
        label: 'Municipio o alcaldía',
        hint: address.isMexico
            ? 'Se completa con el código postal'
            : 'Ingresa el municipio',
        readOnly: address.isMexico,
        enabled: address.hasCountry,
        maxLines: 3,
      ),
      if (address.isMexico)
        RegistrationCatalogSelect(
          inlineLabel: true,
          form: form,
          catalogs: address,
          field: RegistrationField.neighborhood,
          label: 'Colonia',
        )
      else
        RegistrationTextField(
          inlineLabel: true,
          form: form,
          field: RegistrationField.neighborhood,
          label: 'Colonia',
          enabled: address.hasCountry,
          hint: 'Ingresa la colonia',
          capitalization: TextCapitalization.words,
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
      RegistrationHelp(
        !address.hasCountry
            ? 'Selecciona el país para completar tu domicilio.'
            : address.isMexico
            ? 'Ingresa tu código postal y selecciona una de las colonias disponibles.'
            : 'Completa el domicilio manualmente con letras y números.',
      ),
    ],
  );
}
