import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class DesktopIcon extends StatelessWidget {
  const DesktopIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  final IconData? icon;
  final double? size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Icon(
    kIsWeb ? _resolve(icon) : icon,
    size: size,
    color: color,
    semanticLabel: semanticLabel,
  );

  static IconData? _resolve(IconData? icon) => switch (icon) {
    Icons.account_balance_wallet_outlined => const IconData(
      0xe850,
      fontFamily: 'GestoPagoWebIcons',
    ),
    Icons.arrow_back_rounded => const IconData(
      0xe5c4,
      fontFamily: 'GestoPagoWebIcons',
    ),
    Icons.arrow_back => const IconData(0xe5c4, fontFamily: 'GestoPagoWebIcons'),
    Icons.calendar_today_outlined => const IconData(
      0xe935,
      fontFamily: 'GestoPagoWebIcons',
    ),
    Icons.phone_outlined => const IconData(
      0xf0d4,
      fontFamily: 'GestoPagoWebIcons',
    ),
    Icons.cancel_outlined => const IconData(
      0xe888,
      fontFamily: 'GestoPagoWebIcons',
    ),
    Icons.check => const IconData(0xe668, fontFamily: 'GestoPagoWebIcons'),
    Icons.check_rounded => const IconData(
      0xe668,
      fontFamily: 'GestoPagoWebIcons',
    ),
    Icons.check_circle_outline => const IconData(
      0xf0be,
      fontFamily: 'GestoPagoWebIcons',
    ),
    Icons.chevron_right => const IconData(
      0xe5cc,
      fontFamily: 'GestoPagoWebIcons',
    ),
    Icons.copy_outlined => const IconData(
      0xe14d,
      fontFamily: 'GestoPagoWebIcons',
    ),
    Icons.edit_outlined => const IconData(
      0xf097,
      fontFamily: 'GestoPagoWebIcons',
    ),
    Icons.error_outline => const IconData(
      0xf8b6,
      fontFamily: 'GestoPagoWebIcons',
    ),
    Icons.info_outline => const IconData(
      0xe88e,
      fontFamily: 'GestoPagoWebIcons',
    ),
    Icons.keyboard_arrow_down_rounded => const IconData(
      0xe313,
      fontFamily: 'GestoPagoWebIcons',
    ),
    Icons.lock_outline => const IconData(
      0xe899,
      fontFamily: 'GestoPagoWebIcons',
    ),
    Icons.logout => const IconData(0xe9ba, fontFamily: 'GestoPagoWebIcons'),
    Icons.mail_outline_rounded => const IconData(
      0xe159,
      fontFamily: 'GestoPagoWebIcons',
    ),
    Icons.person_outline => const IconData(
      0xf0d3,
      fontFamily: 'GestoPagoWebIcons',
    ),
    Icons.refresh => const IconData(0xe5d5, fontFamily: 'GestoPagoWebIcons'),
    Icons.schedule_outlined => const IconData(
      0xefd6,
      fontFamily: 'GestoPagoWebIcons',
    ),
    Icons.search => const IconData(0xef7a, fontFamily: 'GestoPagoWebIcons'),
    Icons.storefront_outlined => const IconData(
      0xea12,
      fontFamily: 'GestoPagoWebIcons',
    ),
    Icons.visibility_outlined => const IconData(
      0xe8f4,
      fontFamily: 'GestoPagoWebIcons',
    ),
    Icons.visibility_off_outlined => const IconData(
      0xe8f5,
      fontFamily: 'GestoPagoWebIcons',
    ),
    Icons.wifi_off_outlined => const IconData(
      0xe648,
      fontFamily: 'GestoPagoWebIcons',
    ),
    _ => icon,
  };
}
