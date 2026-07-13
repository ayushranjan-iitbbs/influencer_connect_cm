import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_enums.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/animations.dart';

class RoleSelectScreen extends StatelessWidget {
  const RoleSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            FadeSlideIn(delay: const Duration(milliseconds: 40),
                child: const Center(child: AppLogo(size: 38, showText: true))),
            const SizedBox(height: 20),
            FadeSlideIn(
              delay: const Duration(milliseconds: 120),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.35), blurRadius: 30, offset: const Offset(0, 14))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Welcome to India's largest and fastest growing creator community",
                        style: AppText.h1.copyWith(color: Colors.white, fontSize: 27, height: 1.18)),
                    const SizedBox(height: 26),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _AnimatedBadge(icon: Icons.favorite, label: 'Genuine', delay: 260),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _AnimatedBadge(icon: Icons.insights, label: 'Real\nInsights', highlight: true, delay: 360),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _AnimatedBadge(icon: Icons.verified_user, label: 'Verified', delay: 460),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    const Center(
                      child: Text('Powered by Meta APIs',
                          style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 26),
            FadeSlideIn(delay: const Duration(milliseconds: 520),
                child: _roleCard(context, UserRole.creator, Icons.person,
                    "I'm a Content Creator", 'Get paid for genuine collabs.', AppColors.primary)),
            const SizedBox(height: 14),
            FadeSlideIn(delay: const Duration(milliseconds: 600),
                child: _roleCard(context, UserRole.business, Icons.storefront,
                    "I'm a Business", 'Post campaigns in under 2 mins.', AppColors.indigo)),
            const SizedBox(height: 14),
            FadeSlideIn(delay: const Duration(milliseconds: 680),
                child: _roleCard(context, UserRole.agency, Icons.work,
                    "I'm an Agency", 'Get verified creators at scale.', AppColors.goldDark)),
          ],
        ),
      ),
    );
  }

  Widget _roleCard(BuildContext context, UserRole role, IconData icon, String title, String sub, Color c) {
    return PressScale(
      onTap: () => context.push('/login', extra: role),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 16, offset: const Offset(0, 6))],
        ),
        child: Row(children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(color: c.withOpacity(0.12), borderRadius: BorderRadius.circular(16)),
            child: Icon(icon, color: c),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: AppText.h3.copyWith(color: c, fontSize: 18)),
              const SizedBox(height: 3),
              Text(sub, style: AppText.muted),
            ]),
          ),
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(color: c.withOpacity(0.10), shape: BoxShape.circle),
            child: Icon(Icons.arrow_forward_ios, size: 14, color: c),
          ),
        ]),
      ),
    );
  }
}

class _AnimatedBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool highlight;
  final int delay;
  const _AnimatedBadge({required this.icon, required this.label, this.highlight = false, required this.delay});

  @override
  Widget build(BuildContext context) {
    final card = LayoutBuilder(
      builder: (context, constraints) {
        // Keep the badge square and cap its max size so it never forces overflow.
        final side = constraints.maxWidth.clamp(0, 96).toDouble();
        return AspectRatio(
          aspectRatio: 1,
          child: Container(
            constraints: BoxConstraints(maxWidth: side > 0 ? side : 96),
            decoration: BoxDecoration(
              color: highlight ? Colors.white.withOpacity(0.20) : Colors.white.withOpacity(0.10),
              borderRadius: BorderRadius.circular(20),
              border: highlight ? Border.all(color: Colors.white70, width: 1.4) : Border.all(color: Colors.white24),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Decorative glow backdrop
                Positioned(
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.white.withOpacity(highlight ? 0.35 : 0.18),
                          Colors.white.withOpacity(0),
                        ],
                      ),
                    ),
                  ),
                ),
                // Faded watermark icon for depth/texture
                Positioned(
                  right: -10,
                  bottom: -10,
                  child: Transform.rotate(
                    angle: -0.35,
                    child: Icon(
                      icon,
                      size: 52,
                      color: Colors.white.withOpacity(highlight ? 0.16 : 0.10),
                    ),
                  ),
                ),
                // Foreground content
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 17,
                      backgroundColor: Colors.white,
                      child: Icon(icon, size: 18, color: highlight ? AppColors.indigo : AppColors.primary),
                    ),
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600, height: 1.1),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
    return FadeSlideIn(
      delay: Duration(milliseconds: delay),
      offsetY: 14,
      child: highlight ? PulseGlow(strong: true, child: card) : PulseGlow(child: card),
    );
  }
}