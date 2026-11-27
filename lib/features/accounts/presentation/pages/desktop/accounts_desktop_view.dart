import 'package:flutter/material.dart';

import '../../../../../core/ui/desktop/desktop_widgets.dart';
import '../../../data/models/managed_account.dart';

class AccountsDesktopView extends StatefulWidget {
  const AccountsDesktopView({
    super.key,
    required this.accounts,
    required this.status,
    required this.onRefresh,
  });
  final List<ManagedAccount> accounts;
  final Widget status;
  final VoidCallback? onRefresh;
  @override
  State<AccountsDesktopView> createState() => _AccountsDesktopViewState();
}

class _AccountsDesktopViewState extends State<AccountsDesktopView> {
  int? _selectedId;
  @override
  Widget build(BuildContext context) {
    final selected =
        widget.accounts
            .where((account) => account.id == _selectedId)
            .firstOrNull ??
        widget.accounts.firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: DesktopHeading(
                'Mis cuentas',
                subtitle: 'Consulta las cuentas asociadas a tu usuario.',
              ),
            ),
            IconButton(
              tooltip: 'Actualizar cuentas',
              onPressed: widget.onRefresh,
              icon: const Icon(DesktopIcons.refresh),
            ),
          ],
        ),
        const SizedBox(height: 28),
        widget.status,
        if (selected != null)
          DesktopColumns(
            leftFlex: 3,
            rightFlex: 2,
            left: DesktopPanel(
              padding: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: DesktopHeading('Cuentas asociadas', size: 22),
                  ),
                  for (final account in widget.accounts)
                    Material(
                      color: account.id == selected.id
                          ? const Color(0xFFF3EFF8)
                          : Colors.white,
                      child: InkWell(
                        onTap: () => setState(() => _selectedId = account.id),
                        child: Semantics(
                          selected: account.id == selected.id,
                          button: true,
                          child: Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              border: Border(
                                left: BorderSide(
                                  color: account.id == selected.id
                                      ? action
                                      : Colors.transparent,
                                  width: 1,
                                ),
                                bottom: const BorderSide(color: line),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        account.label,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      DesktopStatus(
                                        _status(account),
                                        color: account.isActive
                                            ? success
                                            : muted,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    account.money,
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Selecciona una cuenta para ver su detalle.',
                      style: TextStyle(color: muted),
                    ),
                  ),
                ],
              ),
            ),
            right: DesktopPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Row(
                    children: [
                      Icon(DesktopIcons.accounts, size: 24, color: action),
                      SizedBox(width: 12),
                      Expanded(
                        child: DesktopHeading('Detalle de la cuenta', size: 20),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  DesktopHeading(selected.label, size: 24),
                  const SizedBox(height: 14),
                  DesktopStatus(
                    _status(selected),
                    color: selected.isActive ? success : muted,
                  ),
                  const SizedBox(height: 28),
                  const Divider(),
                  const SizedBox(height: 24),
                  const Text('Saldo total', style: TextStyle(color: muted)),
                  const SizedBox(height: 12),
                  Text(
                    selected.money,
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w600,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Divider(),
                  const SizedBox(height: 24),
                  const DesktopHeading('Disponibilidad', size: 20),
                  const SizedBox(height: 12),
                  Text(
                    selected.isActive
                        ? 'Esta cuenta está disponible para seleccionarla al confirmar un pago.'
                        : 'Esta cuenta no está disponible para realizar pagos.',
                    style: const TextStyle(color: muted, height: 1.6),
                  ),
                  const SizedBox(height: 24),
                  const Divider(),
                  const DesktopReceiptRow('Moneda', 'MXN'),
                  if (selected.lastFour != null)
                    DesktopReceiptRow('Terminación', selected.lastFour!),
                ],
              ),
            ),
          ),
      ],
    );
  }

  String _status(ManagedAccount account) => switch (account.status) {
    'ACTIVA' => 'Activa',
    'INACTIVA' => 'Inactiva',
    _ => 'Estado no disponible',
  };
}
