import 'package:flutter/material.dart';

class DesktopScope extends InheritedWidget {
  const DesktopScope({
    super.key,
    required this.tab,
    required this.onSelect,
    required this.onLogout,
    required this.closing,
    required super.child,
    this.email,
    this.logoutError,
  });
  final ValueNotifier<int> tab;
  final ValueChanged<int> onSelect;
  final VoidCallback onLogout;
  final bool closing;
  final String? email;
  final String? logoutError;
  static DesktopScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DesktopScope>();
  @override
  bool updateShouldNotify(DesktopScope oldWidget) =>
      closing != oldWidget.closing ||
      email != oldWidget.email ||
      logoutError != oldWidget.logoutError;
}
