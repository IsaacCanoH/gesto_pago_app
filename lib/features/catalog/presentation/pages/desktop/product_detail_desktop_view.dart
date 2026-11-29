import 'package:flutter/material.dart';

import '../../../../../app/desktop/desktop_shell.dart';
import '../../../../../core/ui/desktop/desktop_widgets.dart';
import '../../../../../core/ui/service_image.dart';
import '../../../data/models/product.dart';

class ProductDetailDesktopView extends StatelessWidget {
  const ProductDetailDesktopView({
    super.key,
    required this.product,
    required this.form,
    required this.reference,
    required this.amount,
    this.offer,
  });
  final Product product;
  final Widget form;
  final TextEditingController reference;
  final TextEditingController amount;
  final ProductOffer? offer;
  @override
  Widget build(BuildContext context) => DesktopShell(
    title: 'Catálogo / Detalle del producto',
    selected: 0,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const DesktopHeading('Detalle del producto'),
        const SizedBox(height: 28),
        DesktopColumns(
          left: DesktopPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    ServiceImage(
                      name: product.service,
                      serviceId: product.serviceId,
                      size: 64,
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: DesktopHeading(
                        product.service,
                        subtitle: product.description,
                        size: 24,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                form,
              ],
            ),
          ),
          right: ListenableBuilder(
            listenable: Listenable.merge([reference, amount]),
            builder: (context, _) => DesktopPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const DesktopHeading('Resumen', size: 22),
                  const SizedBox(height: 16),
                  DesktopReceiptRow('Servicio', product.service),
                  const Divider(),
                  DesktopReceiptRow(
                    'Producto',
                    offer?.name ??
                        (product.fixed
                            ? 'Selecciona un importe'
                            : product.description),
                  ),
                  const Divider(),
                  DesktopReceiptRow(
                    product.fixed ? 'Destinatario' : 'Referencia',
                    reference.text.trim().isEmpty
                        ? 'Por capturar'
                        : reference.text.trim(),
                  ),
                  const Divider(),
                  DesktopReceiptRow(
                    'Importe',
                    product.fixed
                        ? (offer == null
                              ? 'Por seleccionar'
                              : '\$${offer!.price!.toStringAsFixed(2)} MXN')
                        : (amount.text.trim().isEmpty
                              ? 'Por capturar'
                              : '\$${amount.text.trim()} MXN'),
                  ),
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Volver al catálogo'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
