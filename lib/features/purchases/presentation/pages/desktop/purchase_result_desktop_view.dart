import 'package:flutter/material.dart';

import '../../../../../app/desktop/desktop_shell.dart';
import '../../../../../core/ui/desktop/desktop_widgets.dart';
import '../../../../../core/ui/service_image.dart';
import '../../../data/models/purchase_draft.dart';

class PurchaseResultDesktopView extends StatelessWidget {
  const PurchaseResultDesktopView({
    super.key,
    required this.draft,
    required this.title,
    required this.icon,
    required this.color,
    required this.receipt,
    required this.actions,
    this.description,
  });
  final PurchaseDraft draft;
  final String title;
  final IconData icon;
  final Color color;
  final String? description;
  final Widget receipt;
  final Widget actions;
  @override
  Widget build(BuildContext context) => DesktopShell(
    title: 'Catálogo / Resultado de compra',
    selected: 0,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const DesktopHeading('Resultado de compra'),
        const SizedBox(height: 28),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: DesktopPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 24,
                    runSpacing: 20,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            switch (icon) {
                              Icons.check_circle_outline =>
                                DesktopIcons.checkCircle,
                              Icons.schedule_outlined => DesktopIcons.history,
                              _ => DesktopIcons.warning,
                            },
                            size: 30,
                            color: color,
                          ),
                          const SizedBox(width: 14),
                          Flexible(child: DesktopHeading(title, size: 26)),
                        ],
                      ),
                      Text(
                        draft.amountLabel,
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w500,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (description != null)
                    Text(
                      description!,
                      style: const TextStyle(color: muted, height: 1.5),
                    ),
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      ServiceImage(
                        name: draft.serviceName,
                        serviceId: draft.serviceId,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: DesktopHeading(draft.productName, size: 22),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  DesktopReceiptRow(
                    draft.fixed ? 'Teléfono o identificador' : 'Referencia',
                    draft.reference,
                  ),
                  receipt,
                  const SizedBox(height: 28),
                  actions,
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
