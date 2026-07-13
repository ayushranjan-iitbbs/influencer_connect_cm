import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/campaign.dart';
import '../../../providers/providers.dart';

class PaidCampaignsGrid extends ConsumerWidget {
  const PaidCampaignsGrid({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(campaignsProvider(null));
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: AppColors.dark, borderRadius: BorderRadius.circular(22)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Paid Campaigns', style: AppText.h2.copyWith(color: Colors.white, fontSize: 28)),
        const Text('Real brands. Real money.', style: TextStyle(color: Colors.white70)),
        const SizedBox(height: 16),
        async.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(30),
            child: Center(child: CircularProgressIndicator(color: Colors.white)),
          ),
          error: (e, _) => Padding(
            padding: const EdgeInsets.all(20),
            child: Text('Could not load campaigns.\n$e', style: const TextStyle(color: Colors.white54)),
          ),
          data: (list) {
            if (list.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Text('No campaigns yet. Run the seeder or post from the brand panel.',
                    style: TextStyle(color: Colors.white54)),
              );
            }
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: list.length.clamp(0, 6),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3, mainAxisSpacing: 16, crossAxisSpacing: 12, childAspectRatio: 0.78),
              itemBuilder: (_, i) => _tile(list[i]),
            );
          },
        ),
      ]),
    );
  }

  Widget _tile(Campaign c) => Column(children: [
        Expanded(
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
            clipBehavior: Clip.antiAlias,
            child: c.brandLogo.isEmpty
                ? Center(
                    child: Text(c.brandName.isEmpty ? '?' : c.brandName[0],
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22, color: AppColors.primary)))
                : CachedNetworkImage(imageUrl: c.brandLogo, fit: BoxFit.cover),
          ),
        ),
        const SizedBox(height: 6),
        Text(Money.inr(c.payout),
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ]);
}
