import 'package:flutter/material.dart';

import '../../core/ui/app_widgets.dart';
import '../../core/ui/desktop/desktop_widgets.dart';
import 'desktop_scope.dart';
import 'desktop_theme.dart';

class DesktopShell extends StatelessWidget {
  const DesktopShell({
    super.key,
    required this.title,
    required this.child,
    this.selected,
    this.scroll = true,
    this.navigationEnabled = true,
  });
  final String title;
  final Widget child;
  final int? selected;
  final bool scroll;
  final bool navigationEnabled;
  @override
  Widget build(BuildContext context) {
    final scope = DesktopScope.maybeOf(context);
    final enabled = navigationEnabled && scope?.closing != true;
    final current = selected ?? scope?.tab.value ?? 0;
    const labels = ['Catálogo', 'Historial', 'Mis cuentas'];
    const icons = [
      Icons.storefront_outlined,
      Icons.schedule_outlined,
      Icons.account_balance_wallet_outlined,
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 1000;
        final content = Padding(
          padding: EdgeInsets.all(wide ? 40 : 20),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1440),
              child: child,
            ),
          ),
        );
        return Scaffold(
          body: SafeArea(
            child: Row(
              children: [
                if (wide)
                  Container(
                    width: 228,
                    color: desktopPlum,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Padding(
                          padding: EdgeInsets.fromLTRB(24, 30, 22, 52),
                          child: DesktopBrandMark(light: true),
                        ),
                        for (var i = 0; i < labels.length; i++)
                          Material(
                            color: current == i
                                ? const Color(0xFF624975)
                                : Colors.transparent,
                            child: ListTile(
                              leading: DesktopIcon(
                                icons[i],
                                color: Colors.white,
                                size: 22,
                              ),
                              title: Text(
                                labels[i],
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 8,
                              ),
                              onTap: enabled && scope != null
                                  ? () => scope.onSelect(i)
                                  : null,
                            ),
                          ),
                        const Spacer(),
                        Material(
                          color: desktopPlum,
                          child: ListTile(
                            leading: const DesktopIcon(
                              Icons.logout,
                              color: Colors.white,
                              size: 22,
                            ),
                            title: Text(
                              scope?.closing == true
                                  ? 'Cerrando sesión…'
                                  : 'Cerrar sesión',
                              style: const TextStyle(color: Colors.white),
                            ),
                            onTap: enabled ? scope?.onLogout : null,
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        height: 64,
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          border: Border(bottom: BorderSide(color: line)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                title,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 24),
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: wide
                                    ? 360
                                    : constraints.maxWidth * .42,
                              ),
                              child: Tooltip(
                                excludeFromSemantics: true,
                                message: scope?.customerName ?? 'Mi cuenta',
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    const DesktopIcon(
                                      Icons.person_outline,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 10),
                                    Flexible(
                                      child: Text(
                                        scope?.customerName ?? 'Mi cuenta',
                                        textAlign: TextAlign.right,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(color: muted),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (!wide)
                              IconButton(
                                tooltip: 'Cerrar sesión',
                                onPressed: enabled ? scope?.onLogout : null,
                                icon: const DesktopIcon(Icons.logout),
                              ),
                          ],
                        ),
                      ),
                      if (scope?.logoutError case final error?)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 28,
                            vertical: 8,
                          ),
                          child: FieldError(error),
                        ),
                      Expanded(
                        child: DesktopBackdrop(
                          child: AbsorbPointer(
                            absorbing: !enabled,
                            child: scroll
                                ? SingleChildScrollView(
                                    keyboardDismissBehavior:
                                        ScrollViewKeyboardDismissBehavior
                                            .onDrag,
                                    child: content,
                                  )
                                : child,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  selectedIndex: current,
                  onDestinationSelected: enabled && scope != null
                      ? scope.onSelect
                      : null,
                  destinations: [
                    for (var i = 0; i < labels.length; i++)
                      NavigationDestination(
                        icon: DesktopIcon(icons[i]),
                        label: labels[i],
                      ),
                  ],
                ),
        );
      },
    );
  }
}
