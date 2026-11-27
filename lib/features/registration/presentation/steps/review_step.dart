import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import '../../../../core/ui/app_widgets.dart';
import '../../../../core/ui/desktop/desktop_icons.dart';
import '../controllers/registration_form_controller.dart';
import '../models/registration_step.dart';

class ReviewStep extends StatelessWidget {
  const ReviewStep({super.key, required this.form, required this.onEdit});

  final RegistrationFormController form;
  final ValueChanged<RegistrationStep> onEdit;

  String _summary(RegistrationStep step) => switch (step) {
    RegistrationStep.personal => form.joined([
      RegistrationField.name,
      RegistrationField.middleName,
      RegistrationField.paternalSurname,
      RegistrationField.maternalSurname,
    ]),
    RegistrationStep.identity =>
      form.text(RegistrationField.curp).isNotEmpty &&
              form.text(RegistrationField.rfc).isNotEmpty
          ? 'CURP y RFC capturados'
          : '',
    RegistrationStep.contact => form.text(RegistrationField.email),
    RegistrationStep.address => form.joined([
      RegistrationField.neighborhood,
      RegistrationField.state,
    ], separator: ', '),
    RegistrationStep.employment => form.joined([
      RegistrationField.occupation,
      RegistrationField.monthlyIncome,
    ], separator: ' · '),
    RegistrationStep.security =>
      form.text(RegistrationField.password).isNotEmpty &&
              form.text(RegistrationField.pin).isNotEmpty
          ? 'Contraseña y PIN capturados'
          : '',
    RegistrationStep.review => '',
  };

  @override
  Widget build(BuildContext context) {
    final sections = RegistrationStep.values
        .where((section) => section != RegistrationStep.review)
        .toList();
    if (kIsWeb) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth >= 650
              ? (constraints.maxWidth - 28) / 2
              : constraints.maxWidth;
          return Wrap(
            spacing: 28,
            runSpacing: 24,
            children: [
              for (final section in sections)
                SizedBox(
                  width: width,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                section.title,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Editar ${section.title.toLowerCase()}',
                              onPressed: () => onEdit(section),
                              icon: const Icon(
                                kIsWeb
                                    ? DesktopIcons.edit
                                    : Icons.edit_outlined,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _summary(section).isEmpty
                              ? 'Sin capturar'
                              : _summary(section),
                          style: const TextStyle(color: muted, height: 1.5),
                        ),
                        const SizedBox(height: 24),
                        const Divider(),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      );
    }
    return Surface(
      child: Column(
        children: [
          for (var index = 0; index < sections.length; index++) ...[
            if (index > 0)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Divider(),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 6, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sections[index].title,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          _summary(sections[index]).isEmpty
                              ? 'Sin capturar'
                              : _summary(sections[index]),
                          style: const TextStyle(color: muted, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Editar ${sections[index].title.toLowerCase()}',
                    onPressed: () => onEdit(sections[index]),
                    icon: const Icon(
                      kIsWeb ? DesktopIcons.edit : Icons.edit_outlined,
                      color: action,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
