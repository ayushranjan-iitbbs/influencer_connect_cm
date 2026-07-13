import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

/// The diagonal yellow "inPass required - Paid Campaign" tape overlay.
class InPassTape extends StatelessWidget {
  final double angle;
  const InPassTape({super.key, this.angle = -0.6});
  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: Transform.rotate(
          angle: angle,
          child: Container(
            width: 800,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.gold,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Center(
              child: Text(
                'inPass required  •  Paid Campaign',
                style: TextStyle(
                  color: Colors.black87,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          ),
        ),
      );
}
