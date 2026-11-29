import 'package:flutter/material.dart';

import '../../../../../app/desktop/desktop_shell.dart';
import '../../../../../core/ui/desktop/desktop_widgets.dart';
import '../../../../../core/ui/service_image.dart';

class TransactionDetailDesktopView extends StatelessWidget {
  const TransactionDetailDesktopView({
    super.key,
    required this.product,
    required this.amount,
    required this.status,
    required this.receipt,
    required this.footer,
  });
  final String product;
  final String amount;
  final Widget status;
  final Widget receipt;
  final Widget footer;
  @override
  Widget build(BuildContext context) => DesktopShell(
    title: 'Historial / Detalle de compra',
    selected: 1,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const DesktopHeading('Detalle de compra'),
        const SizedBox(height: 28),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: DesktopPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      ServiceImage(name: product),
                      const SizedBox(width: 16),
                      Expanded(child: DesktopHeading(product, size: 24)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    amount,
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w500,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Align(alignment: Alignment.centerLeft, child: status),
                  const SizedBox(height: 24),
                  receipt,
                  const SizedBox(height: 28),
                  footer,
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
