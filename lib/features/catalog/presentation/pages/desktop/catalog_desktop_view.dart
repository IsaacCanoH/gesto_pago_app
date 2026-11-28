import 'package:flutter/material.dart';

import '../../../../../core/ui/desktop/desktop_table.dart';
import '../../../../../core/ui/desktop/desktop_widgets.dart';
import '../../../../../core/ui/service_image.dart';
import '../../../data/models/product.dart';
import '../../widgets/catalog_welcome.dart';

class CatalogDesktopView extends StatelessWidget {
  const CatalogDesktopView({
    super.key,
    required this.products,
    required this.search,
    required this.filter,
    required this.onSearch,
    required this.onFilter,
    required this.onProduct,
    required this.onRefresh,
    required this.page,
    required this.pageCount,
    this.status,
    this.customerName,
    this.previous,
    this.next,
  });
  final List<Product> products;
  final String? customerName;
  final TextEditingController search;
  final int filter;
  final VoidCallback onSearch;
  final ValueChanged<int> onFilter;
  final ValueChanged<Product> onProduct;
  final VoidCallback? onRefresh;
  final int page;
  final int pageCount;
  final Widget? status;
  final VoidCallback? previous;
  final VoidCallback? next;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      CatalogWelcome(customerName: customerName),
      const SizedBox(height: 12),
      Row(
        children: [
          const Expanded(
            child: DesktopHeading(
              'Catálogo',
              subtitle: 'Recargas y pagos de servicios',
            ),
          ),
          IconButton(
            tooltip: 'Actualizar catálogo',
            onPressed: onRefresh,
            icon: const DesktopIcon(Icons.refresh),
          ),
        ],
      ),
      const SizedBox(height: 28),
      DesktopPanel(
        padding: const EdgeInsets.all(20),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final field = TextField(
              controller: search,
              onChanged: (_) => onSearch(),
              decoration: const InputDecoration(
                labelText: 'Buscar servicio',
                prefixIcon: DesktopIcon(Icons.search),
              ),
            );
            final filters = Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final entry in ['Todos', 'Recargas', 'Servicios'].indexed)
                  ChoiceChip(
                    label: Text(entry.$2),
                    selected: filter == entry.$1,
                    onSelected: (_) => onFilter(entry.$1),
                  ),
              ],
            );
            return constraints.maxWidth < 700
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [field, const SizedBox(height: 16), filters],
                  )
                : Row(
                    children: [
                      Expanded(child: field),
                      const SizedBox(width: 40),
                      filters,
                    ],
                  );
          },
        ),
      ),
      const SizedBox(height: 20),
      if (status != null)
        DesktopPanel(child: status!)
      else
        DesktopTable(
          minWidth: 760,
          headers: const ['Servicio', 'Tipo', 'Importe', ''],
          widths: const {
            0: FlexColumnWidth(3),
            1: FlexColumnWidth(2),
            2: FlexColumnWidth(2),
            3: FlexColumnWidth(1.4),
          },
          rows: [
            for (final product in products)
              [
                Row(
                  children: [
                    ServiceImage(
                      name: product.service,
                      serviceId: product.serviceId,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        product.service,
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          color: ink,
                        ),
                      ),
                    ),
                  ],
                ),
                Text(product.fixed ? 'Recarga móvil' : 'Pago de servicio'),
                Text(product.fixed ? 'Varios importes' : 'Importe libre'),
                DesktopTableLink(
                  label: 'Ver detalle',
                  onPressed: () => onProduct(product),
                ),
              ],
          ],
        ),
      if (pageCount > 1 && status == null) ...[
        const SizedBox(height: 28),
        DesktopPagination(
          page: page,
          total: pageCount,
          previous: previous,
          next: next,
        ),
      ],
    ],
  );
}
