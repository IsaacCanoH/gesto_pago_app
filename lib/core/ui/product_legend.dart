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
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          text,
          style: const TextStyle(
            color: muted,
            fontSize: 12,
            fontStyle: FontStyle.italic,
            height: 1.5,
          ),
        ),
      ),
    );
  }
}
