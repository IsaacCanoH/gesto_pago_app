import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import 'desktop/accounts_desktop_view.dart';

import '../../../../app/theme.dart';
import '../../../../core/ui/app_widgets.dart';
import '../../../../core/ui/status_badge.dart';
import '../../data/accounts_repository.dart';
import '../../data/models/managed_account.dart';
import '../view_models/accounts_view_model.dart';

class AccountsPage extends StatefulWidget {
  const AccountsPage({
    super.key,
    required this.repository,
    required this.token,
    required this.onSessionExpired,
  });

  final AccountsRepository repository;
  final String token;
  final VoidCallback onSessionExpired;

  @override
  State<AccountsPage> createState() => _AccountsPageState();
}

class _AccountsPageState extends State<AccountsPage> {
  late final model = AccountsViewModel(widget.repository, widget.token)..load();
  @override
  void dispose() {
    model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) {
      final error = model.error;
      if (kIsWeb) {
        return AccountsDesktopView(
          accounts: model.accounts,
          onRefresh: model.busy || model.sessionExpired ? null : model.load,
          status: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (model.loading)
                const LinearProgressIndicator(
                  semanticsLabel: 'Cargando cuentas',
                ),
              if (error != null) ...[
                FieldError(error.message),
                if (!model.sessionExpired)
                  TextButton(
                    onPressed: model.load,
                    child: const Text('Reintentar'),
                  ),
              ],
              if (model.sessionExpired)
                TextButton(
                  onPressed: widget.onSessionExpired,
                  child: const Text('Volver a iniciar sesión'),
                ),
              if (!model.loading && error == null && model.accounts.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(28),
                  child: Text('Todavía no tienes cuentas de cargo.'),
                ),
            ],
          ),
        );
      }
      return PageBody(
        children: [
          Row(
            children: [
              const Expanded(
                child: PageHeading(
                  'Mis cuentas',
                  subtitle: 'Consulta tus cuentas y su saldo.',
                ),
              ),
              IconButton(
                tooltip: 'Actualizar cuentas',
                onPressed: model.busy || model.sessionExpired
                    ? null
                    : model.load,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (model.loading)
            const LinearProgressIndicator(semanticsLabel: 'Cargando cuentas'),
          if (error != null) ...[
            FieldError(error.message),
            if (!model.sessionExpired)
              TextButton(
                onPressed: model.load,
                child: const Text('Reintentar'),
              ),
          ],
          if (model.sessionExpired)
            TextButton(
              onPressed: widget.onSessionExpired,
              child: const Text('Volver a iniciar sesión'),
            ),
          if (!model.loading && error == null && model.accounts.isEmpty)
            const Text(
              'Todavía no tienes cuentas de cargo.',
              style: TextStyle(color: muted),
            ),
          for (final account in model.accounts) ...[
            _AccountCard(key: ValueKey(account.id), account: account),
            const SizedBox(height: 12),
          ],
        ],
      );
    },
  );
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({super.key, required this.account});
  final ManagedAccount account;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (account.status) {
      'ACTIVA' => ('Activa', success),
      'INACTIVA' => ('Inactiva', muted),
      _ => ('Estado no disponible', muted),
    };
    return Surface(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              account.label,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 12),
            StatusBadge(label: label, color: color),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 20),
            const Text(
              'Saldo total',
              style: TextStyle(color: muted, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Text(
              account.money,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w500,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              account.isActive
                  ? 'Disponible para seleccionar al confirmar un pago.'
                  : 'Esta cuenta no está disponible para realizar pagos.',
              style: const TextStyle(color: muted, height: 1.5, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
