import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import '../../../../core/ui/desktop/desktop_icons.dart';

class SessionNoticeDialog extends StatelessWidget {
  const SessionNoticeDialog({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: Colors.white,
    surfaceTintColor: Colors.transparent,
    insetPadding: const EdgeInsets.all(24),
    constraints: const BoxConstraints(maxWidth: 400),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
    contentPadding: const EdgeInsets.fromLTRB(24, 18, 24, 8),
    actionsPadding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
    title: Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: const Color(0xFFF0EBF5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const DesktopIcon(
            Icons.devices_outlined,
            color: action,
            size: 24,
          ),
        ),
        const SizedBox(width: 14),
        const Expanded(
          child: Text(
            'Sesión cerrada',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    ),
    content: Text(
      message,
      style: const TextStyle(color: muted, fontSize: 15, height: 1.5),
    ),
    actions: [
      FilledButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Entendido'),
      ),
    ],
  );
}
