import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/constants/app_enums.dart';
import '../../../data/models/campaign.dart';

class SwipeCard extends StatelessWidget {
  final Campaign campaign;

  /// When true (user has no inPass), the whole card is covered by the
  /// "inPass required" caution-tape overlay.
  final bool locked;
  const SwipeCard({super.key, required this.campaign, this.locked = false});

  @override
  Widget build(BuildContext context) {
    final c = campaign;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 24,
              offset: const Offset(0, 12),
              spreadRadius: 2),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(fit: StackFit.expand, children: [
        // Cover
        c.coverImage.isEmpty
            ? Container(color: Colors.white)
            : CachedNetworkImage(imageUrl: c.coverImage, fit: BoxFit.cover),
        // Bottom info gradient
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black87],
              ),
            ),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(c.title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text('${c.location}  •  ${c.deliverables.join(", ")}',
                      style: const TextStyle(color: Colors.white70)),
                  const SizedBox(height: 10),
                  Row(children: [
                    Text(
                        c.type == CampaignType.paid
                            ? Money.inr(c.payout)
                            : 'Barter',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900)),
                    if (c.freeProduct)
                      const Text('  + Free Product',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700)),
                    const Spacer(),
                    const Text('Read more',
                        style: TextStyle(
                            color: Colors.white,
                            decoration: TextDecoration.underline)),
                  ]),
                ]),
          ),
        ),
        // Single big inPass caution-tape cross, aligned exactly corner-to-corner.
        if (locked)
          Positioned.fill(
            child: IgnorePointer(
              child: ClipRect(
                child: LayoutBuilder(builder: (ctx, cons) {
                  final w = cons.maxWidth, h = cons.maxHeight;
                  final diag =
                      math.sqrt(w * w + h * h) * 1.25; // a bit past the corners
                  final theta = math.atan2(h, w); // diagonal angle
                  return Stack(alignment: Alignment.center, children: [
                    _band(theta, diag, 'inPass required',
                        rupee: false), // top-left -> bottom-right
                    _band(-theta, diag, 'Paid Campaign',
                        rupee: true), // bottom-left -> top-right
                  ]);
                }),
              ),
            ),
          ),
      ]),
    );
  }

  /// One diagonal tape band sized to the card's diagonal so its ends land on
  /// the corners.
  Widget _band(double angle, double length, String label,
      {required bool rupee}) {
    final sep = rupee
        ? const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child:
                Icon(Icons.currency_rupee, size: 17, color: Color(0xFF1FA85A)))
        : const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Text('•',
                style: TextStyle(
                    color: Colors.black54,
                    fontWeight: FontWeight.w900,
                    fontSize: 16)));
    return Center(
      child: Transform.rotate(
        angle: angle,
        child: OverflowBox(
          minWidth: 0,
          minHeight: 0,
          maxWidth: double.infinity,
          maxHeight: double.infinity,
          child: Container(
            width: length,
            color: AppColors.gold,
            padding: const EdgeInsets.symmetric(vertical: 11),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                for (int i = 0; i < 14; i++) ...[
                  Text(label,
                      style: const TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          letterSpacing: 0.2)),
                  sep,
                ],
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
