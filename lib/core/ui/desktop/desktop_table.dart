import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'desktop_widgets.dart';

class DesktopTable extends StatelessWidget {
  const DesktopTable({
    super.key,
    required this.headers,
    required this.rows,
    this.widths,
    this.minWidth = 900,
  });
  final List<String> headers;
  final List<List<Widget>> rows;
  final Map<int, TableColumnWidth>? widths;
  final double minWidth;

  @override
  Widget build(BuildContext context) => DesktopPanel(
    padding: EdgeInsets.zero,
    child: LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: math.max(constraints.maxWidth, minWidth),
          child: DefaultTextStyle(
            style: const TextStyle(
              fontFamily: 'Roboto',
              fontSize: 18,
              color: muted,
            ),
            child: Table(
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              columnWidths: widths,
              border: const TableBorder(
                horizontalInside: BorderSide(color: line),
              ),
              children: [
                TableRow(
                  decoration: const BoxDecoration(color: Color(0xFFF0EAF7)),
                  children: [
                    for (final header in headers)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
                        child: Semantics(
                          header: true,
                          child: Text(
                            header,
                            style: const TextStyle(
                              color: ink,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                for (final row in rows)
                  TableRow(
                    children: [
                      for (final cell in row)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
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
      minimumSize: const Size(24, 26),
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
        const DesktopIcon(Icons.chevron_right, size: 22),
      ],
    ),
  );
}
