import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_enums.dart';
import '../../data/models/campaign.dart';
import '../../providers/providers.dart';
import 'widgets/swipe_card.dart';
import '../campaigns/all_campaigns_list_screen.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});
  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final _controller = CardSwiperController();
  String? _typeFilter; // null = all (default: show all campaigns)

  @override
  void initState() {
    super.initState();
    _typeFilter = null; // Ensure we start with all campaigns
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(campaignsProvider(_typeFilter));
    final user = ref.watch(currentUserProvider).valueOrNull;
    final uid = ref.watch(sessionUidProvider);
    final appliedIdsAsync = uid == null
        ? const AsyncValue.data(<String>{})
        : ref.watch(appliedCampaignIdsProvider(uid));

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFFB29FD9),
              const Color(0xFFC9B5E0),
              Colors.white,
            ],
            stops: const [0.0, 0.3, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
              child: Row(children: [
                Text('Explore', style: AppText.h1.copyWith(fontSize: 28)),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => const AllCampaignsListScreen()),
                  ),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.grid_view_rounded,
                            size: 15, color: Colors.white),
                        SizedBox(width: 5),
                        Text('All Campaigns',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
              ]),
            ),
            Expanded(
              child: async.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Error: $e')),
                data: (list) {
                  final appliedIds =
                      appliedIdsAsync.valueOrNull ?? const <String>{};
                  final visible =
                      list.where((c) => !appliedIds.contains(c.id)).toList();
                  if (visible.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('No new campaigns to explore right now.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.textMuted)),
                      ),
                    );
                  }
                  return Padding(
                    // Narrower card: more horizontal breathing room.
                    padding: const EdgeInsets.symmetric(horizontal: 36),
                    child: CardSwiper(
                      controller: _controller,
                      cardsCount: visible.length,
                      numberOfCardsDisplayed: visible.length >= 2 ? 2 : 1,
                      backCardOffset: const Offset(0, 28),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      onSwipe: (prev, curr, dir) {
                        _handleSwipe(visible[prev], dir, user);
                        return true;
                      },
                      cardBuilder: (_, i, __, ___) => SwipeCard(
                        campaign: visible[i],
                        locked:
                            user == null || user.inPassTier == InPassTier.none,
                      ),
                    ),
                  );
                },
              ),
            ),
            // Action buttons (undo / reject / like / bookmark)
            Padding(
              padding: const EdgeInsets.only(bottom: 110, top: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _actionBtn(Icons.replay, AppColors.primary,
                      () => _controller.undo()),
                  const SizedBox(width: 18),
                  _actionBtn(Icons.close, AppColors.danger,
                      () => _controller.swipe(CardSwiperDirection.left)),
                  const SizedBox(width: 18),
                  _actionBtn(Icons.favorite, AppColors.heart,
                      () => _controller.swipe(CardSwiperDirection.right)),
                  const SizedBox(width: 18),
                  _actionBtn(Icons.bookmark, AppColors.primary,
                      () => _controller.swipe(CardSwiperDirection.top)),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _filterPill() => GestureDetector(
        onTap: () async {
          final v = await showModalBottomSheet<String?>(
            context: context,
            builder: (_) => Column(mainAxisSize: MainAxisSize.min, children: [
              ListTile(
                  leading: const Icon(Icons.grid_view_rounded),
                  title: const Text('All Campaigns'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => const AllCampaignsListScreen()));
                  }),
              ListTile(
                  title: const Text('Paid'),
                  onTap: () => Navigator.pop(context, 'paid')),
              ListTile(
                  title: const Text('Barter'),
                  onTap: () => Navigator.pop(context, 'barter')),
            ]),
          );
          if (v != null) setState(() => _typeFilter = v);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
              color: AppColors.dark, borderRadius: BorderRadius.circular(30)),
          child: Row(children: [
            Text(
                _typeFilter == null
                    ? 'All Campaigns'
                    : _typeFilter!.toUpperCase(),
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w600)),
            const Icon(Icons.auto_awesome, color: AppColors.gold, size: 16),
          ]),
        ),
      );

  // Bigger, bolder action buttons.
  Widget _actionBtn(IconData i, Color c, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.10), blurRadius: 14)
            ],
          ),
          child: Icon(i, color: c, size: 32, weight: 800, grade: 200),
        ),
      );

  void _handleSwipe(Campaign c, CardSwiperDirection dir, dynamic user) {
    final uid = ref.read(sessionUidProvider);
    if (uid == null) return;
    if (dir == CardSwiperDirection.right) {
      // Like => apply. inPass gate for paid campaigns.
      if (c.type == CampaignType.paid &&
          (user == null || user.inPassTier == InPassTier.none)) {
        _showInPassGate();
        return;
      }
      final me = ref.read(currentUserProvider).valueOrNull;
      ref.read(firestoreServiceProvider).applyToCampaign(
            creatorUid: uid,
            campaignId: c.id,
            campaignTitle: c.title,
            ownerUid: c.ownerUid,
            creatorSnapshot: me?.toSnapshot() ??
                {'uid': uid, 'name': '', 'category': '', 'followers': 0},
          );
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Applied to ${c.brandName} ✓'),
          backgroundColor: AppColors.success));
    } else if (dir == CardSwiperDirection.top) {
      ref
          .read(firestoreProvider)
          .collection('users')
          .doc(uid)
          .collection('bookmarks')
          .doc(c.id)
          .set(c.toMap());
    }
  }

  void _showInPassGate() {
    showModalBottomSheet(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.lock, size: 40, color: AppColors.gold),
          const SizedBox(height: 12),
          Text('inPass required', style: AppText.h3),
          const SizedBox(height: 6),
          const Text('Paid campaigns need an active inPass subscription.',
              textAlign: TextAlign.center),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.push('/inpass');
            },
            child: const Text('Upgrade to Pro'),
          ),
        ]),
      ),
    );
  }
}
