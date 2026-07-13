import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/constants/app_enums.dart';
import '../../data/models/campaign.dart';
import '../../providers/providers.dart';

class CampaignDetailsScreen extends ConsumerStatefulWidget {
  final Campaign campaign;
  const CampaignDetailsScreen({super.key, required this.campaign});

  @override
  ConsumerState<CampaignDetailsScreen> createState() =>
      _CampaignDetailsScreenState();
}

class _CampaignDetailsScreenState extends ConsumerState<CampaignDetailsScreen> {
  bool _expandedAbout = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.campaign;
    final appsAsync = ref.watch(applicationsForCampaignProvider(c.id));
    final appliedCount = appsAsync.valueOrNull?.length ?? 0;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: const Icon(Icons.arrow_back, size: 28),
                  ),
                  const SizedBox(width: 12),
                  Text('Campaign Details',
                      style: AppText.h1.copyWith(fontSize: 26)),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.share_outlined, size: 24),
                    onPressed: () => _shareCampaign(c),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, size: 24),
                    onSelected: (v) async {
                      if (v == 'save') {
                        await _saveCampaign(c);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Campaign saved')),
                          );
                        }
                      } else if (v == 'explore') {
                        if (mounted) context.go('/explore');
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                          value: 'save', child: Text('Save campaign')),
                      PopupMenuItem(
                          value: 'explore', child: Text('Back to Explore')),
                    ],
                  ),
                ],
              ),
            ),
            // Campaign card
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),
                      // Campaign Header Card
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 12)
                          ],
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              width: 80,
                              height: 100,
                              decoration: BoxDecoration(
                                color: AppColors.primarySoft,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: c.brandLogo.isNotEmpty
                                  ? CachedNetworkImage(
                                      imageUrl: c.brandLogo, fit: BoxFit.cover)
                                  : Center(
                                      child: Text(
                                        c.brandName.isEmpty
                                            ? '?'
                                            : c.brandName[0],
                                        style: AppText.h1.copyWith(
                                            color: AppColors.primary,
                                            fontSize: 32),
                                      ),
                                    ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(c.brandName,
                                      style: AppText.h3.copyWith(fontSize: 16)),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Text('By ${c.brandName}',
                                          style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.textMuted)),
                                      const SizedBox(width: 6),
                                      const Icon(Icons.open_in_new,
                                          size: 12, color: AppColors.primary),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      const Icon(Icons.wallet,
                                          size: 18, color: Colors.green),
                                      const SizedBox(width: 6),
                                      Text(
                                        c.type == CampaignType.paid
                                            ? Money.inr(c.payout)
                                            : 'Barter',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.green.withValues(alpha: 0.1),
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
                                                fontSize: 11,
                                                color: Colors.green,
                                                fontWeight: FontWeight.w700)),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),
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
                                            child: _delChip('Reel',
                                                _deliverableCount(c, 'reel'))),
                                        const SizedBox(width: 8),
                                        Expanded(
                                            child: _delChip('Story',
                                                _deliverableCount(c, 'story'))),
                                        const SizedBox(width: 8),
                                        Expanded(
                                            child: _delChip('Post',
                                                _deliverableCount(c, 'post'))),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      // About Campaign
                      _sectionHeader('About Campaign'),
                      const SizedBox(height: 12),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 12)
                          ],
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.location_on,
                                    size: 16, color: AppColors.textMuted),
                                const SizedBox(width: 8),
                                Text(c.location,
                                    style: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textMuted)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                                c.description.isEmpty ? c.title : c.description,
                                style:
                                    const TextStyle(fontSize: 13, height: 1.6)),
                            const SizedBox(height: 8),
                            GestureDetector(
                              onTap: () => setState(
                                  () => _expandedAbout = !_expandedAbout),
                              child: const Text(
                                'Read more',
                                style: TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Creator Requirement
                      _sectionHeader('Creator Requirement'),
                      const SizedBox(height: 12),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 12)
                          ],
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _requirementBox('${c.minFollowers} K', 'Followers'),
                            Container(
                                width: 1, height: 40, color: AppColors.border),
                            _requirementBox('18 - 30', 'Age'),
                            Container(
                                width: 1, height: 40, color: AppColors.border),
                            _requirementBox('M/F', 'Gender'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Campaign completed date
                      Center(
                        child: Column(
                          children: [
                            const Text('Campaign completed on',
                                style: TextStyle(
                                    fontSize: 13, color: AppColors.textMuted)),
                            const SizedBox(height: 4),
                            Text('Jul 19, 2025',
                                style: AppText.h3.copyWith(fontSize: 14)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String title) => Row(
        children: [
          Container(
              width: 4,
              height: 24,
              decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 12),
          Text(title, style: AppText.h3.copyWith(fontSize: 16)),
        ],
      );

  Widget _delChip(String label, String count) => Container(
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

  String _deliverableCount(Campaign c, String type) {
    final needle = type.toLowerCase();
    for (final item in c.deliverables) {
      final txt = item.toLowerCase();
      if (!txt.contains(needle)) continue;
      final m = RegExp(r'(\d+)').firstMatch(txt);
      if (m != null) return m.group(1)!;
      return '1';
    }
    return '0';
  }

  Widget _requirementBox(String value, String label) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: AppText.h3.copyWith(fontSize: 13)),
          const SizedBox(height: 4),
          Text(label,
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
        ],
      );

  void _shareCampaign(Campaign c) {
    final text =
        '${c.title}\nBrand: ${c.brandName}\n${c.type == CampaignType.paid ? Money.inr(c.payout) : 'Barter'}\nLocation: ${c.location}';
    Share.share(text);
  }

  Future<void> _saveCampaign(Campaign c) async {
    final uid = ref.read(sessionUidProvider);
    if (uid == null) return;
    await ref
        .read(firestoreProvider)
        .collection('users')
        .doc(uid)
        .collection('bookmarks')
        .doc(c.id)
        .set(c.toMap());
  }
}
