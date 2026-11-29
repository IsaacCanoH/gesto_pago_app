import 'package:flutter/material.dart';

import '../../../../app/theme.dart';

class CatalogWelcome extends StatelessWidget {
  const CatalogWelcome({super.key, this.customerName});
  final String? customerName;

  @override
  Widget build(BuildContext context) {
    final name = customerName?.trim();
    return Semantics(
      liveRegion: true,
      child: Text(
        name == null || name.isEmpty ? 'Bienvenid@' : 'Bienvenid@, $name',
        style: const TextStyle(
          color: ink,
          fontSize: 16,
          fontWeight: FontWeight.w500,
          height: 1.5,
        ),
      ),
    );
  }
}
