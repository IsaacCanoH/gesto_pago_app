import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import '../../../../core/ui/desktop/desktop_icons.dart';
import '../../domain/validation/password_assessment.dart';

class RegistrationPasswordStrength extends StatelessWidget {
  const RegistrationPasswordStrength({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, _) {
          final assessment = PasswordAssessment(value.text);
          final (label, color) = switch (assessment) {
            PasswordAssessment(isEmpty: true) => ('Sin contraseña', muted),
            PasswordAssessment(isValid: true) => ('Segura', success),
            PasswordAssessment(completed: >= 3) => ('Media', action),
            _ => ('Débil', danger),
          };
          return Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    const Text(
                      'Seguridad de la contraseña',
                      style: TextStyle(fontSize: 13, color: muted),
                    ),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: assessment.progress),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 160),
                  curve: Curves.easeOut,
                  builder: (context, progress, _) => LinearProgressIndicator(
                    value: progress,
                    minHeight: 5,
                    color: color,
                    backgroundColor: line,
                    borderRadius: BorderRadius.circular(3),
                    semanticsLabel:
                        '${assessment.completed} de 5 requisitos cumplidos',
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 18,
                  runSpacing: 8,
                  children: [
                    for (final requirement in PasswordRequirement.values)
                      _Requirement(
                        requirement: requirement,
                        met: assessment.requirements[requirement]!,
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      );
}

class _Requirement extends StatelessWidget {
  const _Requirement({required this.requirement, required this.met});

  final PasswordRequirement requirement;
  final bool met;

  @override
  Widget build(BuildContext context) {
    final label = switch (requirement) {
      PasswordRequirement.length => 'Exactamente 8 caracteres',
      PasswordRequirement.uppercase => 'Una mayúscula',
      PasswordRequirement.lowercase => 'Una minúscula',
      PasswordRequirement.number => 'Un número',
      PasswordRequirement.symbol => 'Un carácter especial',
    };
    return Semantics(
      label: '${met ? 'Cumplido' : 'Falta'}: $label',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DesktopIcon(
            met ? Icons.check_circle_outline : Icons.radio_button_unchecked,
            size: 16,
            color: met ? success : muted,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: met ? success : muted,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
