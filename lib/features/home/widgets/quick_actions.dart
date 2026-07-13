import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/providers.dart';
import '../../../widgets/animations.dart';

class QuickActions extends ConsumerWidget {
  const QuickActions({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cfg = ref.watch(uiConfigProvider).valueOrNull;
    final actions = [
      (
        Icons.mail_outline,
        'Automate\nDMs',
        '/tool/auto-dm',
        cfg?.autoDmBg ?? ''
      ),
      (
        Icons.insights,
        'Check your\nInfluence',
        '/tool/my-influence',
        cfg?.influenceBg ?? ''
      ),
      (Icons.card_giftcard, 'Refer and\nEarn', '/refer', cfg?.referBg ?? ''),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(children: [
        for (final a in actions)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: PressScale(
                onTap: () => context.push(a.$3),
                child: Container(
                  height: 122,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white24),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(fit: StackFit.expand, children: [
                    if (a.$4.isNotEmpty)
                      CachedNetworkImage(
                          imageUrl: a.$4,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) => const SizedBox.shrink()),
                    if (a.$4.isNotEmpty)
                      Container(color: AppColors.primary.withOpacity(0.55)),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a.$2,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  height: 1.1)),
                          Align(
                              alignment: Alignment.bottomRight,
                              child: Icon(a.$1, color: Colors.white, size: 32)),
                        ],
                      ),
                    ),
                  ]),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}
