import 'package:flutter/material.dart';

class ServiceImages extends InheritedNotifier<ValueNotifier<Map<String, int>>> {
  const ServiceImages({
    super.key,
    required ValueNotifier<Map<String, int>> images,
    required super.child,
  }) : super(notifier: images);
  static ServiceImages? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ServiceImages>();
  int? serviceId(String name) => notifier!.value[name.trim().toLowerCase()];
  void register(Map<String, int> entries) {
    final updated = {...notifier!.value, ...entries};
    if (updated.length != notifier!.value.length ||
        entries.entries.any(
          (entry) => notifier!.value[entry.key] != entry.value,
        )) {
      notifier!.value = Map.unmodifiable(updated);
    }
  }
}
