import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import 'desktop_icons.dart';

export '../../../app/theme.dart';
export 'desktop_backdrop.dart';
export 'desktop_icons.dart';

class DesktopHeading extends StatelessWidget {
  const DesktopHeading(this.title, {super.key, this.subtitle, this.size = 30});
  final String title;
  final String? subtitle;
  final double size;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        header: true,
        child: Text(
          title,
          style: TextStyle(
            fontSize: size,
            fontWeight: FontWeight.w600,
            color: ink,
            height: 1.25,
          ),
        ),
      ),
      if (subtitle != null) ...[
        const SizedBox(height: 10),
        Text(
          subtitle!,
          style: const TextStyle(fontSize: 15, color: muted, height: 1.5),
        ),
      ],
    ],
  );
}

class DesktopPanel extends StatelessWidget {
  const DesktopPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(28),
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: line),
    ),
    clipBehavior: Clip.antiAlias,
    child: Material(
      type: MaterialType.transparency,
      child: Padding(padding: padding, child: child),
    ),
  );
}

class DesktopColumns extends StatelessWidget {
  const DesktopColumns({
    super.key,
    required this.left,
    required this.right,
    this.leftFlex = 3,
    this.rightFlex = 2,
  });
  final Widget left;
  final Widget right;
  final int leftFlex;
  final int rightFlex;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => constraints.maxWidth < 800
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [left, const SizedBox(height: 24), right],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: leftFlex, child: left),
              const SizedBox(width: 28),
              Expanded(flex: rightFlex, child: right),
            ],
          ),
  );
}

class DesktopPagination extends StatelessWidget {
  const DesktopPagination({
    super.key,
    required this.page,
    required this.total,
    this.previous,
    this.next,
  });
  final int page;
  final int total;
  final VoidCallback? previous;
  final VoidCallback? next;
  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 24,
    runSpacing: 12,
    children: [
      OutlinedButton(onPressed: previous, child: const Text('Anterior')),
      Text(
        'Página ${page + 1} de $total',
        style: const TextStyle(color: muted),
      ),
      FilledButton(onPressed: next, child: const Text('Siguiente')),
    ],
  );
}

class DesktopReceiptRow extends StatelessWidget {
  const DesktopReceiptRow(this.label, this.value, {super.key, this.copy});
  final String label;
  final String value;
  final VoidCallback? copy;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 18),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(label, style: const TextStyle(color: muted)),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: SelectableText(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
        if (copy != null)
          IconButton(
            tooltip: 'Copiar UPC',
            onPressed: copy,
            icon: const Icon(DesktopIcons.copy, size: 18),
          ),
      ],
    ),
  );
}

class DesktopBrandMark extends StatelessWidget {
  const DesktopBrandMark({super.key, this.light = false});
  final bool light;
  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: light ? Colors.white.withValues(alpha: .12) : action,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            DesktopIcons.accounts,
            size: 24,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          'Gesto Pago',
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w600,
            color: light ? Colors.white : ink,
          ),
        ),
      ],
    ),
  );
}

class DesktopStatus extends StatelessWidget {
  const DesktopStatus(this.label, {super.key, this.color = success});
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 7, color: color),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            label,
            style: TextStyle(color: color, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    ),
  );
}
