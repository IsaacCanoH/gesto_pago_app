import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'desktop_widgets.dart';

class DesktopTable extends StatefulWidget {
  const DesktopTable({
    super.key,
    required this.headers,
    required this.rows,
    this.widths,
    this.minWidth = 900,
    this.horizontalPadding = 24,
  });
  final List<String> headers;
  final List<List<Widget>> rows;
  final Map<int, TableColumnWidth>? widths;
  final double minWidth;
  final double horizontalPadding;

  @override
  State<DesktopTable> createState() => _DesktopTableState();
}

class _DesktopTableState extends State<DesktopTable> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => DesktopPanel(
    padding: EdgeInsets.zero,
    child: LayoutBuilder(
      builder: (context, constraints) => Scrollbar(
        controller: _scroll,
        thumbVisibility: constraints.maxWidth < widget.minWidth,
        notificationPredicate: (notification) =>
            notification.metrics.axis == Axis.horizontal,
        child: SingleChildScrollView(
          controller: _scroll,
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: math.max(constraints.maxWidth, widget.minWidth),
            child: DefaultTextStyle(
              style: const TextStyle(
                fontFamily: 'Arial',
                fontSize: 16,
                color: muted,
              ),
              child: Table(
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                columnWidths: widget.widths,
                border: const TableBorder(
                  horizontalInside: BorderSide(color: line),
                ),
                children: [
                  TableRow(
                    decoration: const BoxDecoration(color: Color(0xFFF5F1F9)),
                    children: [
                      for (final header in widget.headers)
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: widget.horizontalPadding,
                            vertical: 16,
                          ),
                          child: Semantics(
                            header: true,
                            child: Text(
                              header,
                              style: const TextStyle(
                                color: ink,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  for (final row in widget.rows)
                    TableRow(
                      children: [
                        for (final cell in row)
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: widget.horizontalPadding,
                              vertical: 11,
                            ),
                            child: cell,
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class DesktopTableLink extends StatelessWidget {
  const DesktopTableLink({super.key, this.label, required this.onPressed});
  final String? label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      minimumSize: const Size(44, 44),
      padding: EdgeInsets.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      alignment: Alignment.centerRight,
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Flexible(child: Text(label!, style: const TextStyle(fontSize: 16))),
          const SizedBox(width: 8),
        ],
        const Icon(DesktopIcons.chevronRight, size: 16),
      ],
    ),
  );
}
