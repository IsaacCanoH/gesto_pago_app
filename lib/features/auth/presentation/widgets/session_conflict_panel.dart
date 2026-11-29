import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import '../../../../core/ui/app_widgets.dart';
import '../../../../core/ui/desktop/desktop_icons.dart';
import '../../data/models/session_conflict.dart';

class SessionConflictPanel extends StatelessWidget {
  const SessionConflictPanel({
    super.key,
    required this.conflict,
    required this.busy,
    required this.expired,
    required this.onContinue,
    required this.onCancel,
    this.error,
  });

  final SessionConflict conflict;
  final bool busy;
  final bool expired;
  final VoidCallback onContinue;
  final VoidCallback onCancel;
  final String? error;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const DesktopIcon(Icons.info_outline, size: 22, color: action),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              conflict.description,
              style: const TextStyle(
                fontSize: 16,
                height: 1.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),
      const Text(
        'Para continuar aquí, cierra la sesión anterior. '
        'Tus cuentas y operaciones se conservarán.',
        style: TextStyle(color: muted, height: 1.5),
      ),
      if (expired || error != null) ...[
        const SizedBox(height: 16),
        FieldError(
          expired
              ? 'La confirmación ya no está activa. Vuelve a iniciar sesión.'
              : error!,
        ),
      ],
      const SizedBox(height: 28),
      if (!expired)
        FilledButton(
          onPressed: busy ? null : onContinue,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (busy) ...[
                  const SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Flexible(
                  child: Text(
                    busy
                        ? 'Cambiando sesión…'
                        : 'Cerrar sesión anterior y continuar aquí',
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      const SizedBox(height: 8),
      TextButton(
        onPressed: busy ? null : onCancel,
        child: Text(expired ? 'Volver a iniciar sesión' : 'Cancelar'),
      ),
    ],
  );
}
