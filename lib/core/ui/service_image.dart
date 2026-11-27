import 'package:flutter/material.dart';

import '../../app/theme.dart';
import 'service_images.dart';

class ServiceImage extends StatelessWidget {
  const ServiceImage({
    super.key,
    required this.name,
    this.serviceId,
    this.size = 48,
  });
  final String name;
  final int? serviceId;
  final double size;

  static String initials(String name) {
    final words = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();
    if (words.isEmpty) return 'GP';
    final first = words.first.replaceAll(
      RegExp(r'[^a-zA-Z0-9ÁÉÍÓÚÑáéíóúñ]'),
      '',
    );
    if (first.isEmpty) return 'GP';
    if (first.length <= 3) return first.toUpperCase();
    return (words.length > 1 ? first[0] + words[1][0] : first.substring(0, 2))
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final resolvedId =
        serviceId ?? ServiceImages.maybeOf(context)?.serviceId(name);
    final imageUrl = resolvedId == null
        ? null
        : 'https://gestopago.portalventas.net/sistema/images/gestopago/servicios/$resolvedId.png';
    final fallback = Center(
      child: Text(
        initials(name),
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: ink,
        ),
      ),
    );
    return Semantics(
      label: 'Imagen de $name',
      image: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: line),
          borderRadius: BorderRadius.circular(4),
        ),
        padding: const EdgeInsets.all(5),
        child: imageUrl == null
            ? fallback
            : Image.network(
                imageUrl,
                key: ValueKey(imageUrl),
                width: size,
                height: size,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
                webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                loadingBuilder: (context, child, progress) =>
                    progress == null ? child : fallback,
                errorBuilder: (context, error, stack) => fallback,
              ),
      ),
    );
  }
}
