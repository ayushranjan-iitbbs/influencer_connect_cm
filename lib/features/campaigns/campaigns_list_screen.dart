import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/constants/app_enums.dart';
import '../../data/models/campaign.dart';
import '../../providers/providers.dart';
import 'campaign_details_screen.dart';

class CampaignsListScreen extends ConsumerStatefulWidget {
  const CampaignsListScreen({super.key});
  @override
  ConsumerState<CampaignsListScreen> createState() =>
      _CampaignsListScreenState();
}

class _CampaignsListScreenState extends ConsumerState<CampaignsListScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomSpace = 66 + 16 + MediaQuery.of(context).padding.bottom + 12;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Campaign Management',
                style: AppText.h3.copyWith(
                  fontSize: 23,
                  fontWeight: FontWeight.w500,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          // Pill-style tab bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                for (int i = 0; i < 4; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: GestureDetector(
                      onTap: () => _tabController.animateTo(i),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          color: _tabController.index == i
                              ? AppColors.primary
                              : Colors.white,
                          border: Border.all(
                            color: _tabController.index == i
                                ? AppColors.primary
                                : AppColors.border,
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          ['Applied', 'Selected', 'Pending', 'Saved'][i],
                          style: TextStyle(
                            color: _tabController.index == i
                                ? Colors.white
                                : AppColors.textDark,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          // Tab content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildAppliedTab(bottomSpace),
                _buildSelectedTab(bottomSpace),
                _buildPendingTab(bottomSpace),
                _buildSavedTab(bottomSpace),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  Widget _buildAppliedTab(double bottomSpace) {
    final uid = ref.watch(sessionUidProvider);
    if (uid == null) {
      return const Center(
          child: Text('Not logged in',
              style: TextStyle(color: AppColors.textMuted)));
    }
    final async = ref.watch(appliedCampaignsProvider(uid));
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (list) => list.isEmpty
          ? _emptyState('Let\'s get you hired!',
              'Find and apply to relevant campaigns in\n<u>Explore</u>.')
          : Column(children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.2),
                        width: 1.5),
                  ),
                  child: Row(children: [
                    Icon(Icons.info_outlined,
                        color: AppColors.primary, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'You\'ve swiped right on these campaigns. Awaiting your brand response!',
                        style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 13,
                            height: 1.4),
                      ),
                    ),
                  ]),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, bottomSpace),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) => _campaignCard(list[i]),
                ),
              ),
            ]),
    );
  }

  Widget _buildSelectedTab(double bottomSpace) {
    final uid = ref.watch(sessionUidProvider);
    if (uid == null) {
      return const Center(
          child: Text('Not logged in',
              style: TextStyle(color: AppColors.textMuted)));
    }
    final async = ref.watch(selectedCampaignsProvider(uid));
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (list) => list.isEmpty
          ? _emptyState('No selected campaigns yet',
              'When a brand selects you, it will move here automatically.')
          : ListView.separated(
              padding: EdgeInsets.fromLTRB(16, 12, 16, bottomSpace),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _campaignCard(list[i]),
            ),
    );
  }

  Widget _buildPendingTab(double bottomSpace) {
    final uid = ref.watch(sessionUidProvider);
    if (uid == null) {
      return const Center(
          child: Text('Not logged in',
              style: TextStyle(color: AppColors.textMuted)));
    }
    final async = ref.watch(pendingApplicationsProvider(uid));
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.error_outline, size: 48, color: Colors.red.shade300),
            const SizedBox(height: 12),
            Text('Error loading pending applications',
                style: TextStyle(
                    color: AppColors.textDark, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(e.toString(),
                style:
                    const TextStyle(fontSize: 12, color: AppColors.textMuted),
                textAlign: TextAlign.center),
          ]),
        ),
      ),
      data: (list) => list.isEmpty
          ? _emptyState(
              'All caught up!', 'Check back soon for responses from brands.')
          : ListView.separated(
              padding: EdgeInsets.fromLTRB(16, 12, 16, bottomSpace),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _applicationCard(list[i]),
            ),
    );
  }

  Widget _buildSavedTab(double bottomSpace) {
    final uid = ref.watch(sessionUidProvider);
    if (uid == null) {
      return const Center(
          child: Text('Not logged in',
              style: TextStyle(color: AppColors.textMuted)));
    }
    final async = ref.watch(bookmarkedCampaignsProvider(uid));
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (list) => list.isEmpty
          ? _emptyState('No saved campaigns yet',
              'Swipe up on campaigns in Explore to save them here.')
          : ListView.separated(
              padding: EdgeInsets.fromLTRB(16, 12, 16, bottomSpace),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _campaignCard(list[i]),
            ),
    );
  }

  Widget _emptyState(String title, String subtitle) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.campaign_outlined,
              size: 64, color: AppColors.primary.withValues(alpha: 0.3)),
          const SizedBox(height: 20),
          Text(title, style: AppText.h3.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textMuted, height: 1.5),
          ),
        ]),
      ),
    );
  }

  Widget _campaignCard(Campaign c) => Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => CampaignDetailsScreen(campaign: c),
              ),
            );
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12)
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Row(children: [
              Container(
                width: 92,
                height: 100,
                color: AppColors.border,
                child: c.coverImage.isEmpty
                    ? const SizedBox.expand()
                    : CachedNetworkImage(
                        imageUrl: c.coverImage, fit: BoxFit.cover),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(c.brandName,
                            style: AppText.h3.copyWith(fontSize: 14)),
                        const SizedBox(height: 2),
                        Text(c.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.textMuted)),
                        const SizedBox(height: 6),
                        Text(
                            c.type == CampaignType.paid
                                ? Money.inr(c.payout)
                                : 'Barter',
                            style: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w700)),
                      ]),
                ),
              ),
            ]),
          ),
        ),
      );

  Widget _applicationCard(Map<String, dynamic> app) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12)
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(app['campaignTitle'] ?? 'Campaign',
                        style: AppText.h3.copyWith(fontSize: 14)),
                    const SizedBox(height: 4),
                    Text('Applied on ${_formatDate(app['appliedAt'])}',
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textMuted)),
                  ]),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text('Pending',
                  style: TextStyle(
                      fontSize: 11,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600)),
            ),
          ]),
        ]),
      );

  String _formatDate(dynamic timestamp) {
    try {
      if (timestamp is Timestamp) {
        return '${timestamp.toDate().month}/${timestamp.toDate().day}';
      }
      return 'Recently';
    } catch (_) {
      return 'Recently';
    }
  }
}
