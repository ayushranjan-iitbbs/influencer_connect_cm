import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/constants/app_enums.dart';
import '../../data/models/campaign.dart';
import '../../providers/providers.dart';
import 'campaign_details_screen.dart';

class AllCampaignsListScreen extends ConsumerStatefulWidget {
  const AllCampaignsListScreen({super.key});
  @override
  ConsumerState<AllCampaignsListScreen> createState() =>
      _AllCampaignsListScreenState();
}

class _AllCampaignsListScreenState
    extends ConsumerState<AllCampaignsListScreen> {
  String? _typeFilter;
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(campaignsProvider(_typeFilter));

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: const Icon(Icons.arrow_back, size: 28),
                  ),
                  const SizedBox(width: 12),
                  Text('All Campaigns',
                      style: AppText.h1.copyWith(fontSize: 26)),
                ],
              ),
            ),
            // Info banner
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'You can see all campaigns here, but you can apply only if your subscription and profile match the campaign.',
                  style: TextStyle(
                      color: AppColors.primary, fontSize: 12, height: 1.5),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Search and filter
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Search',
                        prefixIcon: const Icon(Icons.search,
                            color: AppColors.textMuted),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 12),
                      ),
                      onChanged: (v) =>
                          setState(() => _searchQuery = v.toLowerCase()),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: GestureDetector(
                      onTap: () async {
                        final v = await showModalBottomSheet<String?>(
                          context: context,
                          builder: (_) =>
                              Column(mainAxisSize: MainAxisSize.min, children: [
                            ListTile(
                                title: const Text('All'),
                                onTap: () => Navigator.pop(context, null)),
                            ListTile(
                                title: const Text('Paid'),
                                onTap: () => Navigator.pop(context, 'paid')),
                            ListTile(
                                title: const Text('Barter'),
                                onTap: () => Navigator.pop(context, 'barter')),
                          ]),
                        );
                        if (v != null || v == null)
                          setState(() => _typeFilter = v);
                      },
                      child: const Icon(Icons.filter_list,
                          color: AppColors.primary),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Campaign list
            Expanded(
              child: async.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Error: $e')),
                data: (list) {
                  var filtered = list;
                  if (_searchQuery.isNotEmpty) {
                    filtered = list
                        .where((c) =>
                            c.brandName.toLowerCase().contains(_searchQuery) ||
                            c.title.toLowerCase().contains(_searchQuery))
                        .toList();
                  }
                  return filtered.isEmpty
                      ? const Center(
                          child: Text('No campaigns found',
                              style: TextStyle(color: AppColors.textMuted)))
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (_, i) => _campaignCard(filtered[i]),
                        );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _campaignCard(Campaign c) => GestureDetector(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => CampaignDetailsScreen(campaign: c)),
        ),
        child: Builder(builder: (context) {
          final appsAsync = ref.watch(applicationsForCampaignProvider(c.id));
          final appliedCount = appsAsync.valueOrNull?.length ?? 0;
          return Container(
            decoration: BoxDecoration(
              color: const Color(0xFF151825),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12), blurRadius: 18)
              ],
            ),
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Logo/Image
                Container(
                  width: 104,
                  height: 118,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: c.brandLogo.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: c.brandLogo, fit: BoxFit.cover)
                      : c.coverImage.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: c.coverImage, fit: BoxFit.cover)
                          : Center(
                              child: Text(
                                c.brandName.isEmpty ? '?' : c.brandName[0],
                                style: AppText.h1.copyWith(
                                    color: AppColors.primary, fontSize: 32),
                              ),
                            ),
                ),
                const SizedBox(width: 12),
                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.brandName,
                        style: AppText.h3
                            .copyWith(fontSize: 15, color: Colors.white),
                      ),
                      const SizedBox(height: 2),
                      Text('By ${c.brandName}',
                          style: const TextStyle(
                              fontSize: 11, color: Colors.white70)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.wallet,
                              size: 16, color: Colors.green),
                          const SizedBox(width: 4),
                          Text(
                            c.type == CampaignType.paid
                                ? Money.inr(c.payout)
                                : 'Barter',
                            style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: Colors.white),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.people,
                                size: 14, color: Colors.green),
                            const SizedBox(width: 4),
                            const Text('Creators Applied',
                                style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.green,
                                    fontWeight: FontWeight.w600)),
                            const SizedBox(width: 4),
                            Text('$appliedCount',
                                style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.green,
                                    fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Deliverables
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF242A3D),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _deliverableChip(
                                  'Reel',
                                  c.deliverables.contains('1 Reel') ||
                                          c.deliverables.contains('Reel')
                                      ? '1'
                                      : '0'),
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: _deliverableChip('Story', '1')),
                            const SizedBox(width: 8),
                            Expanded(child: _deliverableChip('Post', '0')),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      );

  Widget _deliverableChip(String label, String count) => Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF313956),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label,
                style: const TextStyle(
                    fontSize: 10,
                    color: Colors.white70,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 3),
            Text(count,
                style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                    fontWeight: FontWeight.w700)),
          ],
        ),
      );
}
