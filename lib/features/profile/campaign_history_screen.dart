import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../providers/providers.dart';

class CampaignHistoryScreen extends ConsumerWidget {
  const CampaignHistoryScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(campaignHistoryProvider);
    return Scaffold(
      appBar: AppBar(leading: const BackButton(),
          title: Text('Campaign History', style: AppText.h2.copyWith(color: AppColors.primary))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.primarySoft)),
          child: Row(children: const [
            Icon(Icons.info_outline, color: AppColors.textMuted), SizedBox(width: 10),
            Expanded(child: Text("View all the campaigns you've applied to, collaborated on, and completed.",
                style: TextStyle(color: AppColors.textMuted))),
          ]),
        ),
        const SizedBox(height: 30),
        history.maybeWhen(
          data: (list) => list.isEmpty
              ? const Padding(padding: EdgeInsets.symmetric(vertical: 80),
                  child: Center(child: Text('No campaigns found',
                      style: TextStyle(fontSize: 22, color: AppColors.textMuted))))
              : Column(children: list.map((c) => Card(
                  child: ListTile(
                    title: Text(c.brandName),
                    subtitle: Text(c.title),
                    trailing: Text(Money.inr(c.payout), style: const TextStyle(fontWeight: FontWeight.w700)),
                  ))).toList()),
          orElse: () => const Center(child: CircularProgressIndicator()),
        ),
      ]),
    );
  }
}
