import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/config/app_config.dart';

/// Uses assets/images/logo.png if you drop your logo there; otherwise falls
/// back to a painted bookmark mark.
class AppLogo extends StatelessWidget {
  final double size;
  final bool showText;
  const AppLogo({super.key, this.size = 72, this.showText = false});

  @override
  Widget build(BuildContext context) {
    final mark = ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.28),
      child: Image.asset(
        'assets/images/logo.png',
        width: size, height: size, fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          width: size, height: size,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(size * 0.28),
          ),
          child: CustomPaint(painter: _BookmarkPainter()),
        ),
      ),
    );
    if (!showText) return mark;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      mark,
      const SizedBox(width: 10),
      Text(AppConfig.appName,
          style: TextStyle(fontSize: size * 0.34, fontWeight: FontWeight.w800, color: AppColors.primary)),
    ]);
  }
}

class _BookmarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.06
      ..strokeJoin = StrokeJoin.round;
    final m = size.width * 0.26;
    final path = Path()
      ..moveTo(m, m)
      ..lineTo(m, size.height - m * 0.6)
      ..lineTo(size.width / 2, size.height - m * 1.4)
      ..lineTo(size.width - m, size.height - m * 0.6)
      ..lineTo(size.width - m, m)
      ..close();
    canvas.drawPath(path, p);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
