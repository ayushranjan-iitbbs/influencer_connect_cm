import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

/// A diagonal yellow caution-tape band with repeating text.
/// Two of these crossed (opposite angles) form the "inPass required" X overlay.
class InPassTape extends StatelessWidget {
  final double angle;
  final String label;   // e.g. 'Paid Campaign' or 'inPass required'
  final bool rupee;     // green ₹ separator (else a dot)

  const InPassTape({
    super.key,
    this.angle = -0.5,
    required this.label,
    this.rupee = false,
  });

  @override
  Widget build(BuildContext context) {
    final sep = rupee
        ? const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Icon(Icons.currency_rupee, size: 16, color: Color(0xFF1FA85A)),
          )
        : const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Text('•', style: TextStyle(color: Colors.black54, fontWeight: FontWeight.w900, fontSize: 15)),
          );

    return IgnorePointer(
      child: Transform.rotate(
        angle: angle,
        child: Container(
          width: 700, // wider than the card so it runs corner-to-corner (the card clips it)
          color: AppColors.gold,
          padding: const EdgeInsets.symmetric(vertical: 10),
          // Non-scrolling scroll view => Row gets unbounded width (no overflow
          // assertion) and is clipped to the band width.
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (int i = 0; i < 12; i++) ...[
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      letterSpacing: 0.2,
                    ),
                  ),
                  sep,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}