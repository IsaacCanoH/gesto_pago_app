import 'package:flutter/material.dart';

class DesktopBackdrop extends StatelessWidget {
  const DesktopBackdrop({super.key, required this.child, this.topInset = 0});

  final Widget child;
  final double topInset;

  @override
  Widget build(BuildContext context) => SizedBox.expand(
    child: CustomPaint(painter: _CornerPainter(topInset), child: child),
  );
}

class _CornerPainter extends CustomPainter {
  const _CornerPainter(this.topInset);

  final double topInset;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final paint = Paint()..color = const Color(0xFFE9E2F2);
    canvas.drawCircle(Offset(size.width + 20, topInset - 32), 154, paint);
    paint.color = const Color(0xFFDBCFEB);
    canvas.drawCircle(Offset(size.width - 85, topInset - 44), 78, paint);
    paint.color = const Color(0xFFECE5F4);
    canvas.drawCircle(Offset(-44, size.height + 46), 132, paint);
    paint.color = const Color(0xFFD9CBEA);
    canvas.drawCircle(Offset(40, size.height + 8), 28, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CornerPainter oldDelegate) =>
      topInset != oldDelegate.topInset;
}
