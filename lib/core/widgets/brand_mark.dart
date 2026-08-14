import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 34, this.inverted = false});

  final double size;
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Taste Archive 로고',
      child: CustomPaint(
        size: Size.square(size),
        painter: _BrandMarkPainter(inverted: inverted),
      ),
    );
  }
}

class _BrandMarkPainter extends CustomPainter {
  const _BrandMarkPainter({required this.inverted});
  final bool inverted;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = inverted ? Colors.white : AppColors.primary;
    final circle = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.drawOval(circle, paint);

    final notch = Path()
      ..moveTo(size.width * 0.38, 0)
      ..lineTo(size.width * 0.62, 0)
      ..lineTo(size.width * 0.62, size.height * 0.31)
      ..lineTo(size.width * 0.5, size.height * 0.23)
      ..lineTo(size.width * 0.38, size.height * 0.31)
      ..close();
    canvas.drawPath(
      notch,
      Paint()..color = inverted ? AppColors.primary : AppColors.surface,
    );
    canvas.drawCircle(
      Offset(size.width * 0.67, size.height * 0.7),
      size.width * 0.085,
      Paint()..color = const Color(0xFFE3B35A),
    );
  }

  @override
  bool shouldRepaint(covariant _BrandMarkPainter oldDelegate) {
    return oldDelegate.inverted != inverted;
  }
}
