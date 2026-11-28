import '../core/ui/desktop/desktop_icons.dart';

import 'package:flutter/foundation.dart';

import 'desktop/desktop_shell.dart';

import 'package:flutter/material.dart';

import '../core/ui/app_widgets.dart';
import '../features/accounts/data/accounts_repository.dart';
import '../features/accounts/presentation/pages/accounts_page.dart';
import '../features/catalog/data/catalog_repository.dart';
import '../features/catalog/presentation/pages/catalog_page.dart';
import '../features/catalog/presentation/pages/product_detail_page.dart';
import '../features/history/data/history_repository.dart';
import '../features/history/presentation/pages/history_page.dart';
import '../features/purchases/data/purchases_repository.dart';
import 'theme.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.catalogRepository,
    required this.accountsRepository,
    required this.historyRepository,
    required this.purchasesRepository,
    required this.token,
    required this.onExit,
    required this.onLogout,
    this.closingSession = false,
    this.logoutError,
    this.desktopTab,
    this.customerName,
  });

  final CatalogRepository catalogRepository;
  final AccountsRepository accountsRepository;
  final HistoryRepository historyRepository;
  final PurchasesRepository purchasesRepository;
  final String token;
  final VoidCallback onExit;
  final Future<void> Function() onLogout;
  final bool closingSession;
  final String? logoutError;
  final ValueNotifier<int>? desktopTab;
  final String? customerName;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;

  void _selectTab(int tab) => setState(() => _tab = tab);

  Widget _webBody(int tab) => KeyedSubtree(
    key: ValueKey(tab),
    child: switch (tab) {
      1 => HistoryPage(
        repository: widget.historyRepository,
        token: widget.token,
        consultPurchase: (upc) =>
            widget.purchasesRepository.consult(widget.token, upc),
        onSessionExpired: widget.onExit,
      ),
      2 => AccountsPage(
        repository: widget.accountsRepository,
        token: widget.token,
        onSessionExpired: widget.onExit,
      ),
      _ => CatalogPage(
        repository: widget.catalogRepository,
        token: widget.token,
        onSessionExpired: widget.onExit,
        onProductSelected: (product) => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ProductDetailPage(
              product: product,
              loadAccounts: () =>
                  widget.purchasesRepository.loadAccounts(widget.token),
              consultPurchase: (upc) =>
                  widget.purchasesRepository.consult(widget.token, upc),
              submitPurchase: (request) =>
                  widget.purchasesRepository.submit(widget.token, request),
            ),
          ),
        ),
      ),
    },
  );
  @override
  Widget build(BuildContext context) => kIsWeb
      ? ValueListenableBuilder<int>(
          valueListenable: widget.desktopTab!,
          builder: (context, tab, _) => DesktopShell(
            title: const ["Catálogo", "Historial", "Mis cuentas"][tab],
            selected: tab,
            child: _webBody(tab),
          ),
        )
      : PopScope(
          canPop: _tab == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && _tab != 0) _selectTab(0);
          },
          child: Scaffold(
            appBar: AppBar(
              automaticallyImplyLeading: false,
              toolbarHeight: widget.customerName == null ? 64 : 82,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BrandMark(),
                  if (widget.customerName case final name?) ...[
                    const SizedBox(height: 3),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ],
              ),
              bottom: const PreferredSize(
                preferredSize: Size.fromHeight(1),
                child: Divider(),
              ),
              actions: [
                IconButton(
                  tooltip: 'Cerrar sesión',
                  icon: widget.closingSession
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            semanticsLabel: 'Cerrando sesión',
                          ),
                        )
                      : const DesktopIcon(Icons.logout),
                  onPressed: widget.closingSession ? null : widget.onLogout,
                ),
              ],
            ),
            body: Column(
              children: [
                if (widget.logoutError case final error?)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 480),
                        child: FieldError(error),
                      ),
                    ),
                  ),
                Expanded(
                  child: AbsorbPointer(
                    absorbing: widget.closingSession,
                    child: IndexedStack(
                      index: _tab,
                      children: [
                        CatalogPage(
                          repository: widget.catalogRepository,
                          token: widget.token,
                          onSessionExpired: widget.onExit,
                          onProductSelected: (product) =>
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => ProductDetailPage(
                                    product: product,
                                    loadAccounts: () => widget
                                        .purchasesRepository
                                        .loadAccounts(widget.token),
                                    consultPurchase: (upc) => widget
                                        .purchasesRepository
                                        .consult(widget.token, upc),
                                    submitPurchase: (request) => widget
                                        .purchasesRepository
                                        .submit(widget.token, request),
                                  ),
                                ),
                              ),
                        ),
                        if (_tab == 1)
                          HistoryPage(
                            repository: widget.historyRepository,
                            token: widget.token,
                            consultPurchase: (upc) => widget.purchasesRepository
                                .consult(widget.token, upc),
                            onSessionExpired: widget.onExit,
                          )
                        else
                          const SizedBox.shrink(),
                        if (_tab == 2)
                          AccountsPage(
                            repository: widget.accountsRepository,
                            token: widget.token,
                            onSessionExpired: widget.onExit,
                          )
                        else
                          const SizedBox.shrink(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            bottomNavigationBar: DecoratedBox(
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: line)),
              ),
              child: NavigationBar(
                selectedIndex: _tab,
                onDestinationSelected: _selectTab,
                backgroundColor: Colors.white,
                surfaceTintColor: Colors.transparent,
                indicatorColor: const Color(0xFFEDE4F7),
                height: 64,
                destinations: const [
                  NavigationDestination(
                    icon: DesktopIcon(Icons.storefront_outlined, color: muted),
                    selectedIcon: DesktopIcon(
                      Icons.storefront_outlined,
                      color: action,
                    ),
                    label: 'Catálogo',
                  ),
                  NavigationDestination(
                    icon: DesktopIcon(Icons.schedule_outlined, color: muted),
                    selectedIcon: DesktopIcon(
                      Icons.schedule_outlined,
                      color: action,
                    ),
                    label: 'Historial',
                  ),
                  NavigationDestination(
                    icon: DesktopIcon(
                      Icons.account_balance_wallet_outlined,
                      color: muted,
                    ),
                    selectedIcon: DesktopIcon(
                      Icons.account_balance_wallet_outlined,
                      color: action,
                    ),
                    label: 'Mis cuentas',
                  ),
                ],
              ),
            ),
          ),
        );
}
