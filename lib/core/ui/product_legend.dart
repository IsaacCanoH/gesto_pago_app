import 'package:flutter/material.dart';

import '../../app/theme.dart';

class ProductLegend extends StatelessWidget {
  const ProductLegend(this.value, {super.key});
  final String? value;

  @override
  Widget build(BuildContext context) {
    final text =
        value
            ?.replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
            .trim() ??
        '';
    if (text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Leyenda del producto',
            style: TextStyle(
              color: ink,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            text,
            style: const TextStyle(color: muted, fontSize: 13, height: 1.5),
          ),
        ],
      ),
    );
  }
}
