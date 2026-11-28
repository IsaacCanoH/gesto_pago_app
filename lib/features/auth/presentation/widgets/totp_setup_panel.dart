import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/ui/desktop/desktop_widgets.dart';
import '../../data/models/totp_enrollment.dart';

class TotpSetupPanel extends StatelessWidget {
  const TotpSetupPanel({super.key, required this.enrollment});

  final TotpEnrollment enrollment;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: enrollment.key));
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Clave copiada')));
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text(
        'Escanear código QR',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
      ),
      const SizedBox(height: 8),
      const Text(
        'Abre Google Authenticator, pulsa + y elige Escanear un código QR.',
        style: TextStyle(color: muted, height: 1.5),
      ),
      const SizedBox(height: 16),
      LayoutBuilder(
        builder: (context, constraints) => Center(
          child: QrImageView(
            data: enrollment.uri.toString(),
            version: QrVersions.auto,
            size: math.min(220, constraints.maxWidth),
            padding: const EdgeInsets.all(16),
            backgroundColor: Colors.white,
            semanticsLabel: 'Código QR para vincular tu cuenta de Gesto Pago con el autenticador',
          ),
        ),
      ),
      const SizedBox(height: 20),
      const Row(
        children: [
          Expanded(child: Divider()),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('O', style: TextStyle(color: muted, fontSize: 14)),
          ),
          Expanded(child: Divider()),
        ],
      ),
      const SizedBox(height: 20),
      const Text(
        'Introducir clave de configuración',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
      ),
      const SizedBox(height: 8),
      const Text(
        'Si estás en el mismo teléfono, abre Authenticator, pulsa + y elige Introducir clave de configuración.',
        style: TextStyle(color: muted, height: 1.5),
      ),
      const SizedBox(height: 16),
      const Text(
        'Nombre de la cuenta',
        style: TextStyle(color: muted, fontSize: 13),
      ),
      const SizedBox(height: 6),
      SelectableText(enrollment.account, style: const TextStyle(fontSize: 14)),
      const SizedBox(height: 16),
      const Text(
        'Clave de configuración',
        style: TextStyle(color: muted, fontSize: 13),
      ),
      const SizedBox(height: 6),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: line),
          borderRadius: BorderRadius.circular(4),
        ),
        child: SelectableText(
          enrollment.key,
          style: const TextStyle(fontSize: 15, letterSpacing: 1),
        ),
      ),
      Align(
        alignment: Alignment.centerRight,
        child: TextButton.icon(
          onPressed: () => _copy(context),
          icon: const DesktopIcon(Icons.copy_outlined, size: 18),
          label: const Text('Copiar clave'),
        ),
      ),
      const Text(
        'Tipo de clave: Basada en tiempo',
        style: TextStyle(color: muted, fontSize: 14),
      ),
      const SizedBox(height: 24),
      const Divider(),
      const SizedBox(height: 24),
    ],
  );
}
