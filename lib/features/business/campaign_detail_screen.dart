import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/constants/app_enums.dart';
import '../../data/models/campaign.dart';
import '../../providers/providers.dart';

class CampaignDetailScreen extends ConsumerWidget {
  final Campaign campaign;
  const CampaignDetailScreen({super.key, required this.campaign});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = campaign;
    final isPaid = c.type == CampaignType.paid;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(slivers: [
        SliverAppBar(
          expandedHeight: 240,
          pinned: true,
          backgroundColor: AppColors.primary,
          leading: const BackButton(color: Colors.white),
          actions: [
            IconButton(
              tooltip: 'Delete campaign',
              icon: const Icon(Icons.delete_outline, color: Colors.white),
              onPressed: () => _confirmDelete(context, ref),
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: c.coverImage.isEmpty
                ? Container(color: AppColors.primary)
                : Stack(fit: StackFit.expand, children: [
                    CachedNetworkImage(
                        imageUrl: c.coverImage, fit: BoxFit.cover),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black54],
                        ),
                      ),
                    ),
                  ]),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(c.brandName.isEmpty ? 'Brand' : c.brandName,
                  style: AppText.muted.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(c.title, style: AppText.h1.copyWith(fontSize: 24)),
              const SizedBox(height: 14),
              Wrap(spacing: 10, runSpacing: 10, children: [
                _chip(
                  isPaid ? Money.inr(c.payout) : 'Barter',
                  isPaid ? AppColors.success : AppColors.gold,
                  isPaid ? Icons.payments : Icons.card_giftcard,
                ),
                if (c.freeProduct)
                  _chip('Free product', AppColors.indigo, Icons.redeem),
                _chip(c.location, AppColors.primary, Icons.location_on),
              ]),
              const SizedBox(height: 22),
              Text('Deliverables', style: AppText.h3),
              const SizedBox(height: 8),
              if (c.deliverables.isEmpty)
                Text('—', style: AppText.muted)
              else
                ...c.deliverables.map((d) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(children: [
                        const Icon(Icons.check_circle,
                            color: AppColors.primary, size: 18),
                        const SizedBox(width: 8),
                        Text(d, style: AppText.body),
                      ]),
                    )),
              const SizedBox(height: 22),
              Text('Requirements', style: AppText.h3),
              const SizedBox(height: 8),
              _reqRow('Min followers',
                  c.minFollowers > 0 ? '${c.minFollowers}+' : 'Any'),
              _reqRow('inPass required', c.inPassRequired ? 'Yes' : 'No'),
              const SizedBox(height: 22),
              Text('Selected Creators', style: AppText.h3),
              const SizedBox(height: 8),
              _selectedCreatorsSection(ref),
              const SizedBox(height: 22),
              if (c.description.isNotEmpty) ...[
                Text('About this campaign', style: AppText.h3),
                const SizedBox(height: 8),
                Text(c.description, style: AppText.body.copyWith(height: 1.55)),
                const SizedBox(height: 22),
              ],
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(color: AppColors.danger),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => _confirmDelete(context, ref),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete Campaign',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(height: 20),
            ]),
          ),
        ),
      ]),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: const Text('Delete campaign?'),
        content: Text(
            '"${campaign.title}" will be permanently removed. This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dCtx),
              child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () async {
              Navigator.pop(dCtx);
              try {
                await ref
                    .read(firestoreServiceProvider)
                    .deleteDoc('campaigns', campaign.id);
                if (context.mounted) {
                  Navigator.pop(context); // close detail screen
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Campaign deleted'),
                        backgroundColor: AppColors.success),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text('Delete failed: $e'),
                        backgroundColor: AppColors.danger),
                  );
                }
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, Color color, IconData icon) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(20)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(label,
              style: TextStyle(
                  color: color, fontWeight: FontWeight.w700, fontSize: 13)),
        ]),
      );

  Widget _reqRow(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Expanded(child: Text(k, style: AppText.muted)),
          Text(v, style: const TextStyle(fontWeight: FontWeight.w700)),
        ]),
      );

  Widget _selectedCreatorsSection(WidgetRef ref) {
    final async = ref.watch(applicationsForCampaignProvider(campaign.id));
    return async.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(12),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) =>
          Text('Failed to load selected creators: $e', style: AppText.muted),
      data: (list) {
        final selected = list
            .where((a) => a.status == 'selected' || a.status == 'connected')
            .toList();
        if (selected.isEmpty) {
          return Text('No creators selected yet.', style: AppText.muted);
        }
        return Column(
          children: selected.map((app) {
            final creator = app.creator;
            final photo = (creator['photoUrl'] ?? '').toString();
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.primarySoft,
                    backgroundImage: photo.isNotEmpty
                        ? CachedNetworkImageProvider(photo)
                        : null,
                    child: photo.isEmpty
                        ? Text(
                            (creator['name'] ?? '?').toString().isEmpty
                                ? '?'
                                : (creator['name'] ?? '?').toString()[0],
                            style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold),
                          )
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          (creator['name'] ?? 'Creator').toString(),
                          style: AppText.h3.copyWith(fontSize: 14),
                        ),
                        Text(
                          (creator['category'] ?? '').toString(),
                          style: AppText.muted,
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.check_circle, color: AppColors.success),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
