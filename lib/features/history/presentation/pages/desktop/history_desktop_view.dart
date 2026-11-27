import 'package:flutter/material.dart';

import '../../../../../core/formatting/payment_date.dart';
import '../../../../../core/ui/app_widgets.dart';
import '../../../../../core/ui/desktop/desktop_table.dart';
import '../../../../../core/ui/desktop/desktop_widgets.dart';
import '../../../../../core/ui/service_image.dart';
import '../../../../purchases/data/models/purchase_result.dart';
import '../../../data/models/transaction.dart';
import '../../view_models/history_view_model.dart';

class HistoryDesktopView extends StatelessWidget {
  const HistoryDesktopView({
    super.key,
    required this.model,
    required this.status,
    required this.pagination,
    required this.onDetail,
  });
  final HistoryViewModel model;
  final Widget status;
  final Widget pagination;
  final ValueChanged<PurchaseTransaction> onDetail;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          const Expanded(
            child: DesktopHeading(
              'Historial de pagos',
              subtitle: 'Consulta tus pagos y el estado de cada operación.',
            ),
          ),
          IconButton(
            tooltip: 'Actualizar historial',
            onPressed: model.canChangePage ? model.retry : null,
            icon: const Icon(DesktopIcons.refresh),
          ),
        ],
      ),
      const SizedBox(height: 28),
      status,
      if (model.transactions.isNotEmpty) ...[
        DesktopTable(
          minWidth: 900,
          horizontalPadding: 16,
          headers: const ['Producto', 'Fecha y hora', 'Importe', 'Estado', ''],
          widths: const {
            0: FlexColumnWidth(3),
            1: FlexColumnWidth(2),
            2: FlexColumnWidth(1.8),
            3: FlexColumnWidth(1.8),
            4: FlexColumnWidth(2.3),
          },
          rows: [
            for (final item in model.transactions)
              [
                Row(
                  children: [
                    ServiceImage(name: item.product),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.product,
                            style: const TextStyle(
                              color: ink,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'UPC ${item.upc}',
                            style: const TextStyle(fontSize: 12, color: muted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Text(formatPaymentDate(item.createdAt)),
                Text(
                  '${item.money} MXN',
                  style: const TextStyle(
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                DesktopStatus(
                  item.statusLabel,
                  color: switch (item.status) {
                    PurchaseStatus.successful => success,
                    PurchaseStatus.pending => const Color(0xFF805300),
                    PurchaseStatus.rejected => danger,
                  },
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    DesktopTableLink(
                      label: 'Ver detalle',
                      onPressed: () => onDetail(item),
                    ),
                    if (item.status == PurchaseStatus.pending) ...[
                      const SizedBox(height: 8),
                      OutlinedButton(
                        onPressed: model.loading || model.isConsulting(item.upc)
                            ? null
                            : () => model.consult(item),
                        child: Text(
                          model.isConsulting(item.upc)
                              ? 'Consultando…'
                              : 'Consultar estado',
                        ),
                      ),
                    ],
                    if (model.consultError(item.upc) case final error?)
                      FieldError(error),
                  ],
                ),
              ],
          ],
        ),
        if (model.totalPages > 1) ...[
          const SizedBox(height: 24),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: pagination,
            ),
          ),
        ],
      ],
    ],
  );
}
