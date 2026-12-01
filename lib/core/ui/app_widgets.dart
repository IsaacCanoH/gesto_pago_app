import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'desktop/desktop_icons.dart';
import 'app_backdrop.dart';

import '../../app/theme.dart';

class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => AppBackdrop(
    child: SafeArea(
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ),
    ),
  );
}

class PageHeading extends StatelessWidget {
  const PageHeading(this.title, {super.key, this.subtitle});
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: Theme.of(context).textTheme.headlineMedium
            ?.copyWith(fontWeight: FontWeight.w500),
      ),
      if (subtitle != null) ...[
        const SizedBox(height: 6),
        Text(subtitle!, style: const TextStyle(color: muted, fontSize: 16)),
      ],
    ],
  );
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const DesktopIcon(
        Icons.account_balance_wallet_outlined,
        size: 44,
        color: ink,
      ),
      const SizedBox(width: 12),
      const Flexible(
        child: Text(
          'Gesto Pago',
          style: TextStyle(
            color: ink,
            fontSize: 22,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    ],
  );
}

class FieldError extends StatelessWidget {
  const FieldError(this.message, {super.key});
  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: DesktopIcon(Icons.error_outline, size: 18, color: danger),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: danger, fontSize: 13, height: 1.45),
            ),
          ),
        ],
      ),
    ),
  );
}

class FieldSuccess extends StatelessWidget {
  const FieldSuccess(this.message, {super.key});
  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: DesktopIcon(
              Icons.check_circle_outline,
              size: 18,
              color: success,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: success,
                fontSize: 13,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class Surface extends StatelessWidget {
  const Surface({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(kIsWeb ? 4 : 6),
      side: const BorderSide(color: line),
    ),
    clipBehavior: Clip.antiAlias,
    child: child,
  );
}

class ReceiptRow extends StatelessWidget {
  const ReceiptRow(this.label, this.value, {super.key, this.strong = false});
  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: strong ? ink : muted,
              fontWeight: strong ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontWeight: strong ? FontWeight.bold : FontWeight.w500,
              fontSize: strong ? 17 : 14,
            ),
          ),
        ),
      ],
    ),
  );
}

class ProductMark extends StatelessWidget {
  const ProductMark({super.key, required this.fixed});
  final bool fixed;

  @override
  Widget build(BuildContext context) => Container(
    width: 44,
    height: 44,
    decoration: BoxDecoration(
      color: const Color(0xFFEEE6F7),
      borderRadius: BorderRadius.circular(12),
    ),
    child: DesktopIcon(
      fixed ? Icons.smartphone_outlined : Icons.receipt_long_outlined,
      color: action,
    ),
  );
}
