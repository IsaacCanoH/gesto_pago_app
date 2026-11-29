import 'package:flutter/material.dart';

import '../../../../../app/desktop/desktop_shell.dart';
import '../../../../../core/ui/desktop/desktop_widgets.dart';

class PurchaseDesktopView extends StatelessWidget {
  const PurchaseDesktopView({
    super.key,
    required this.receipt,
    required this.form,
    required this.processing,
  });
  final Widget receipt;
  final Widget form;
  final bool processing;
  @override
  Widget build(BuildContext context) => DesktopShell(
    title: 'Catálogo / Revisar compra',
    selected: 0,
    navigationEnabled: !processing,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const DesktopHeading(
          'Revisar compra',
          subtitle: 'Confirma los datos antes de autorizar el pago.',
        ),
        const SizedBox(height: 28),
        DesktopColumns(
          leftFlex: 1,
          rightFlex: 1,
          left: DesktopPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const DesktopHeading('Detalle del pago', size: 22),
                const SizedBox(height: 20),
                receipt,
                const SizedBox(height: 24),
                TextButton(
                  onPressed: processing
                      ? null
                      : () => Navigator.of(context).pop(),
                  child: const Text('Volver al producto'),
                ),
              ],
            ),
          ),
          right: DesktopPanel(child: form),
        ),
      ],
    ),
  );
}
