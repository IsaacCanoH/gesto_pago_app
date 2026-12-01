import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import '../../../../core/ui/desktop/desktop_icons.dart';
import '../../data/models/purchase_result.dart';

class PaymentIssue extends StatelessWidget {
  const PaymentIssue({super.key, required this.result});

  final PurchaseResult result;

  @override
  Widget build(BuildContext context) {
    if (!result.hasIssue) return const SizedBox.shrink();
    final provider = result.providerMessage;
    final communication = result.communicationDetail;
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Divider(),
          const SizedBox(height: 16),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: 1),
                child: DesktopIcon(Icons.info_outline, size: 20, color: danger),
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Motivo del fallo',
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    color: danger,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _IssueRow(
            label: 'Mensaje de Gestopago',
            message:
                provider ??
                (communication == null
                    ? 'No hay un motivo registrado para este pago.'
                    : 'No hay un mensaje de Gestopago registrado para este pago.'),
          ),
          if (result.providerTransactionId case final transactionId?) ...[
            const SizedBox(height: 16),
            _IssueRow(label: 'ID de transacción', message: transactionId),
          ],
          if (communication != null) ...[
            const SizedBox(height: 16),
            _IssueRow(
              label: 'Información de la aplicación',
              message: communication,
            ),
          ],
          if (result.providerHttpStatus case final code?) ...[
            const SizedBox(height: 16),
            _IssueRow(label: 'Respuesta HTTP', message: '$code'),
          ],
        ],
      ),
    );
  }
}

class _IssueRow extends StatelessWidget {
  const _IssueRow({required this.label, required this.message});

  final String label;
  final String message;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Padding(
          padding: const EdgeInsets.only(left: 28),
          child: Text(
            label,
            style: const TextStyle(fontSize: 15, height: 1.5, color: muted),
          ),
        ),
      ),
      const SizedBox(width: 16),
      Expanded(
        child: SelectableText(
          message,
          textAlign: TextAlign.end,
          style: const TextStyle(fontSize: 15, height: 1.5, color: ink),
        ),
      ),
    ],
  );
}
