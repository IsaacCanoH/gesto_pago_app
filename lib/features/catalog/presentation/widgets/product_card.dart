import '../../../../core/ui/desktop/desktop_icons.dart';

import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import '../../../../core/ui/service_image.dart';
import '../../data/models/product.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.onPressed,
    required this.borderRadius,
  });
  final Product product;
  final VoidCallback onPressed;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: borderRadius,
      side: const BorderSide(color: line),
    ),
    clipBehavior: Clip.antiAlias,
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      horizontalTitleGap: 14,
      leading: ServiceImage(
        name: product.service,
        serviceId: product.serviceId,
      ),
      title: Text(
        product.service,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          height: 1.3,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text(
          product.fixed
              ? 'Recarga móvil · Varios importes'
              : 'Pago de servicio · Importe libre',
          style: const TextStyle(color: muted, fontSize: 13, height: 1.5),
        ),
      ),
      trailing: const DesktopIcon(Icons.chevron_right, size: 20, color: muted),
      onTap: onPressed,
    ),
  );
}
