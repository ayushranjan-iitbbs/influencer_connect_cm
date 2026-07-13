import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../data/models/hero_banner.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../providers/providers.dart';
import '../../widgets/section_header.dart';
import '../../widgets/animations.dart';
import 'widgets/quick_actions.dart';
import 'widgets/trending_audio_row.dart';
import 'widgets/tips_carousel.dart';
import 'all_tips_screen.dart';
import 'all_audio_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  Timer? _topBadgeSwapTimer;
  bool _showEngagement = false;

  @override
  void initState() {
    super.initState();
    _topBadgeSwapTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _showEngagement = !_showEngagement);
    });
  }

  @override
  void dispose() {
    _topBadgeSwapTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Responsive bottom space: floating nav (66) + its margin (16) + system inset.
    final bottomSpace = 66 + 16 + MediaQuery.of(context).padding.bottom + 12;
    final uid = ref.watch(sessionUidProvider);
    final notifications = ref.watch(notificationsProvider).valueOrNull ??
        const <Map<String, dynamic>>[];
    final readIds = uid == null
        ? const <String>{}
        : (ref.watch(notificationReadIdsProvider(uid)).valueOrNull ??
            const <String>{});
    final unreadCount = notifications
        .where((n) => !readIds.contains((n['id'] ?? '').toString()))
        .length;
    final user = ref.watch(currentUserProvider).valueOrNull;
    final isPaid = user?.isPaid ?? false;
    final engagement = user?.engagementRate ?? 0;
    final topCtaText = !isPaid
        ? 'Upgrade to Pro'
        : (_showEngagement
            ? 'Engagement ${engagement.toStringAsFixed(1)}%'
            : 'Pro');

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.only(bottom: bottomSpace),
          physics: const BouncingScrollPhysics(),
          children: [
            // Top bar
            FadeSlideIn(
              delay: const Duration(milliseconds: 40),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Row(children: [
                  PressScale(
                    onTap: () => context.push('/inpass'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 10),
                      decoration: BoxDecoration(
                        gradient: AppColors.goldGradient,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                              color: AppColors.gold.withOpacity(0.4),
                              blurRadius: 14,
                              offset: const Offset(0, 5))
                        ],
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.workspace_premium,
                            size: 18, color: Colors.black87),
                        const SizedBox(width: 6),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 280),
                          transitionBuilder: (child, anim) => FadeTransition(
                            opacity: anim,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, 0.2),
                                end: Offset.zero,
                              ).animate(anim),
                              child: child,
                            ),
                          ),
                          child: Text(
                            topCtaText,
                            key: ValueKey(topCtaText),
                            style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Colors.black87),
                          ),
                        ),
                      ]),
                    ),
                  ),
                  const Spacer(),
                  _circleIcon(Icons.play_arrow_rounded,
                      () => context.push('/tutorial')),
                  _notificationIcon(unreadCount,
                      onTap: () => context.push('/notifications')),
                  _circleIcon(Icons.chat_bubble_outline,
                      () => context.push('/selected-chats')),
                ]),
              ),
            ),
            const SizedBox(height: 16),
            FadeSlideIn(
              delay: const Duration(milliseconds: 160),
              child: const _HeroCarousel(),
            ),
            const SizedBox(height: 14),
            FadeSlideIn(
              delay: const Duration(milliseconds: 200),
              child: const _PromoBannerWidget(),
            ),
            const SizedBox(height: 18),
            FadeSlideIn(
                delay: const Duration(milliseconds: 220),
                child: const QuickActions()),
            const SizedBox(height: 14),
            const Center(
              child: Text('Using Official Meta APIs',
                  style: TextStyle(
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w700,
                      fontSize: 13)),
            ),
            const SizedBox(height: 22),
            FadeSlideIn(
                delay: const Duration(milliseconds: 280),
                child: _chargeCard(context)),
            const SizedBox(height: 24),

            FadeSlideIn(
              delay: const Duration(milliseconds: 320),
              child: _FeaturedCampaignCard(),
            ),
            const SizedBox(height: 10),
            SectionHeader('Trending IG Audio',
                onSeeAll: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const AllAudioScreen()))),
            const TrendingAudioRow(),
            const SizedBox(height: 10),
            SectionHeader('Tips & Tricks',
                onSeeAll: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const AllTipsScreen()))),
            const TipsCarousel(section: 'tips'),
            const SizedBox(height: 10),
            SectionHeader('Inhacks'),
            const TipsCarousel(section: 'inhacks', grid: true),
            const SizedBox(height: 10),
            Center(
              child: Text('Built for creators,\nbuilt by creators.',
                  textAlign: TextAlign.center,
                  style: AppText.display
                      .copyWith(color: AppColors.border, fontSize: 32)),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _circleIcon(IconData i, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(left: 10),
        child: PressScale(
          onTap: onTap,
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)
              ],
            ),
            child: Icon(i, color: AppColors.primary, size: 20),
          ),
        ),
      );

  Widget _notificationIcon(int unreadCount, {required VoidCallback onTap}) =>
      Padding(
        padding: const EdgeInsets.only(left: 10),
        child: PressScale(
          onTap: onTap,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.05), blurRadius: 8)
                  ],
                ),
                child: const Icon(Icons.notifications_none,
                    color: AppColors.primary, size: 20),
              ),
              if (unreadCount > 0)
                Positioned(
                  right: -2,
                  top: -4,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 18),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.danger,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      unreadCount > 99 ? '99+' : '$unreadCount',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );

  Widget _chargeCard(BuildContext context) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 12,
                offset: const Offset(0, 4))
          ],
        ),
        child: Row(children: [
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(7)),
                child: const Text('New',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 12),
              Text('How much do you charge for a Reel?', style: AppText.h3),
              const SizedBox(height: 6),
              Text('Know what to charge for your next brand Collaboration.',
                  style: AppText.muted),
              const SizedBox(height: 16),
              PressScale(
                onTap: () => context.push('/tool/collab-charges'),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  decoration: BoxDecoration(
                      gradient: AppColors.goldGradient,
                      borderRadius: BorderRadius.circular(10)),
                  child: const Text('Calculate now  ›',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w700)),
                ),
              ),
            ]),
          ),
          const Text('₹',
              style: TextStyle(
                  fontSize: 70,
                  color: AppColors.gold,
                  fontWeight: FontWeight.w900)),
        ]),
      );
}

/// Home carousel: shows admin-managed hero banners from Firestore (images only).
/// Hidden entirely when no banners exist.
class _HeroCarousel extends ConsumerStatefulWidget {
  const _HeroCarousel();

  @override
  ConsumerState<_HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends ConsumerState<_HeroCarousel> {
  final PageController _controller = PageController();
  Timer? _autoScrollTimer;
  int _currentPage = 0;
  int _autoScrollCount = 0;

  void _startAutoScroll(int count) {
    if (_autoScrollCount == count) return;
    _autoScrollCount = count;
    _autoScrollTimer?.cancel();
    if (count <= 1) return;
    _autoScrollTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_controller.hasClients) return;
      final next = (_currentPage + 1) % count;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final banners =
        ref.watch(heroBannersProvider).valueOrNull ?? const <HeroBanner>[];
    _startAutoScroll(banners.length);
    if (banners.isEmpty) return const SizedBox.shrink();

    return Column(children: [
      SizedBox(
        height: 168,
        child: PageView(
            controller: _controller,
            onPageChanged: (i) => _currentPage = i,
            children: banners.map((b) => _bannerCard(context, b)).toList()),
      ),
      if (banners.length > 1) ...[
        const SizedBox(height: 10),
        Center(
          child: SmoothPageIndicator(
            controller: _controller,
            count: banners.length,
            effect: const ExpandingDotsEffect(
                activeDotColor: AppColors.primary,
                dotColor: AppColors.border,
                dotHeight: 7,
                dotWidth: 7),
          ),
        ),
      ],
    ]);
  }

  Widget _bannerCard(BuildContext context, HeroBanner b) => GestureDetector(
        onTap: () {
          if (b.title.isEmpty && b.subtitle.isEmpty) return;
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (b.image.isNotEmpty)
                      CachedNetworkImage(
                        imageUrl: b.image,
                        width: double.infinity,
                        height: 200,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => Container(
                            height: 200, color: AppColors.primarySoft),
                      ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (b.title.isNotEmpty)
                            Text(b.title,
                                style: AppText.h3.copyWith(fontSize: 18)),
                          if (b.title.isNotEmpty && b.subtitle.isNotEmpty)
                            const SizedBox(height: 6),
                          if (b.subtitle.isNotEmpty)
                            Text(b.subtitle,
                                style: AppText.muted.copyWith(height: 1.4)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.indigo,
            borderRadius: BorderRadius.circular(12),
          ),
          clipBehavior: Clip.antiAlias,
          child: b.image.isEmpty
              ? const SizedBox.shrink()
              : CachedNetworkImage(
                  imageUrl: b.image,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => const SizedBox.shrink(),
                ),
        ),
      );
}

/// Featured campaign card showing the first campaign from explore screen
class _FeaturedCampaignCard extends ConsumerWidget {
  const _FeaturedCampaignCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    final async = ref.watch(campaignsProvider(null));
    final locked = user == null || !user.isPaid;

    return async.when(
      loading: () => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          height: 420,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (e, _) => const SizedBox.shrink(),
      data: (list) {
        if (list.isEmpty) return const SizedBox.shrink();
        final c = list[0]; // First campaign
        return GestureDetector(
          onTap: () {
            if (locked) {
              context.push('/inpass');
              return;
            }
            context.go('/explore');
          },
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            height: 420,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                  spreadRadius: 2,
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(fit: StackFit.expand, children: [
              // Cover image
              c.coverImage.isEmpty
                  ? Container(color: Colors.white)
                  : CachedNetworkImage(
                      imageUrl: c.coverImage, fit: BoxFit.cover),
              // Brand name overlay
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    c.brandName,
                    style: AppText.h1.copyWith(
                      color: AppColors.primary,
                      fontSize: 32,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              // Bottom gradient info
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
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
                      Text(
                        c.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            Money.inr(c.payout),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Paid Campaign',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (locked)
                Positioned.fill(
                  child: IgnorePointer(
                    child: ClipRect(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final width = constraints.maxWidth;
                          final height = constraints.maxHeight;
                          final diagonal =
                              math.sqrt(width * width + height * height) * 1.25;
                          final angle = math.atan2(height, width);
                          return Stack(
                            alignment: Alignment.center,
                            children: [
                              _tapeBand(
                                angle,
                                diagonal,
                                'inPass required',
                                rupee: false,
                              ),
                              _tapeBand(
                                -angle,
                                diagonal,
                                'Paid Campaign',
                                rupee: true,
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
            ]),
          ),
        );
      },
    );
  }

  Widget _tapeBand(double angle, double length, String label,
      {required bool rupee}) {
    final separator = rupee
        ? const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Icon(
              Icons.currency_rupee,
              size: 17,
              color: Color(0xFF1FA85A),
            ),
          )
        : const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              '•',
              style: TextStyle(
                color: Colors.black54,
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
          );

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
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (int i = 0; i < 14; i++) ...[
                    Text(
                      label,
                      style: const TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        letterSpacing: 0.2,
                      ),
                    ),
                    separator,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Promotional banner: upsell for free users, campaigns link for paid users.
class _PromoBannerWidget extends ConsumerWidget {
  const _PromoBannerWidget();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    final banner = ref.watch(promoBannerProvider).valueOrNull;
    if (banner == null || banner.image.isEmpty || !banner.active)
      return const SizedBox.shrink();
    final isPaid = user?.isPaid ?? false;
    return GestureDetector(
      onTap: () => isPaid ? context.push('/explore') : context.push('/inpass'),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, 4))
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            CachedNetworkImage(
              imageUrl: banner.image,
              width: double.infinity,
              height: 140,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => Container(
                height: 140,
                color: AppColors.primarySoft,
              ),
            ),
            if (!isPaid)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.6)
                      ],
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Unlock Premium',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 15)),
                      Icon(Icons.arrow_forward, color: Colors.white, size: 18),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
