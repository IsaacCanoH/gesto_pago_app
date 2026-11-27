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
      DesktopIcons.catalog,
      DesktopIcons.history,
      DesktopIcons.accounts,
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
                    width: 240,
                    color: desktopPlum,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Padding(
                          padding: EdgeInsets.fromLTRB(24, 28, 24, 48),
                          child: DesktopBrandMark(light: true),
                        ),
                        for (var i = 0; i < labels.length; i++)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                            child: Material(
                              color: current == i
                                  ? const Color(0xFF604578)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                              clipBehavior: Clip.antiAlias,
                              child: ListTile(
                                leading: Icon(
                                  icons[i],
                                  color: Colors.white,
                                  size: 22,
                                ),
                                title: Text(
                                  labels[i],
                                  style: TextStyle(
                                    color: current == i
                                        ? Colors.white
                                        : const Color(0xFFE1D6EC),
                                    fontWeight: current == i
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                    fontSize: 15,
                                  ),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 6,
                                ),
                                onTap: enabled && scope != null
                                    ? () => scope.onSelect(i)
                                    : null,
                              ),
                            ),
                          ),
                        const Spacer(),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24),
                          child: Divider(color: Color(0xFF665174)),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: Material(
                            color: desktopPlum,
                            child: ListTile(
                              leading: const Icon(
                                DesktopIcons.logout,
                                color: Color(0xFFE1D6EC),
                                size: 22,
                              ),
                              title: Text(
                                scope?.closing == true
                                    ? 'Cerrando sesión…'
                                    : 'Cerrar sesión',
                                style: const TextStyle(
                                  color: Color(0xFFE1D6EC),
                                  fontSize: 15,
                                ),
                              ),
                              onTap: enabled ? scope?.onLogout : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        height: 76,
                        padding: EdgeInsets.symmetric(
                          horizontal: wide ? 40 : 20,
                        ),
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
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: muted,
                                ),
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
                                  children: [
                                    Flexible(
                                      child: Text(
                                        scope?.customerName ?? 'Mi cuenta',
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.right,
                                        style: const TextStyle(
                                          color: ink,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF0EAF7),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(
                                        DesktopIcons.profile,
                                        size: 19,
                                        color: action,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (!wide) ...[
                              const SizedBox(width: 8),
                              IconButton(
                                tooltip: 'Cerrar sesión',
                                onPressed: enabled ? scope?.onLogout : null,
                                icon: const Icon(DesktopIcons.logout, size: 21),
                              ),
                            ],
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
                        icon: Icon(icons[i], size: 23),
                        label: labels[i],
                      ),
                  ],
                ),
        );
      },
    );
  }
}
