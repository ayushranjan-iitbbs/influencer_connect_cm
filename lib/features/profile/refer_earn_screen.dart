import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../providers/providers.dart';

class ReferEarnScreen extends ConsumerStatefulWidget {
  const ReferEarnScreen({super.key});
  @override
  ConsumerState<ReferEarnScreen> createState() => _ReferEarnScreenState();
}

class _ReferEarnScreenState extends ConsumerState<ReferEarnScreen> {
  String _tab = 'successful';
  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    final refs = ref.watch(referralsProvider(_tab));
    final code = user?.referralCode ?? '------';

    return Scaffold(
      appBar: AppBar(leading: const BackButton(), title: const Text('Refer & Earn'),
          backgroundColor: AppColors.primary, foregroundColor: Colors.white),
      body: ListView(children: [
        Container(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
          decoration: const BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
          ),
          child: Column(children: [
            Text('Earn 50% on Every Referral', textAlign: TextAlign.center,
                style: AppText.h1.copyWith(color: Colors.white, fontSize: 30)),
            const SizedBox(height: 16),
            const Icon(Icons.card_giftcard, color: AppColors.gold, size: 64),
          ]),
        ),
        const SizedBox(height: 16),
        _info('Invite your friends and earn 50% on every successful inPass purchase.'),
        const SizedBox(height: 10),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.gold)),
          child: const Text('Top users are already earning ₹55K+ per month', textAlign: TextAlign.center),
        ),
        const SizedBox(height: 16),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(16)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Row(children: [Icon(Icons.group, color: Colors.white), SizedBox(width: 8),
              Text('Invite your friends', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700))]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text(code, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  GestureDetector(
                    onTap: () { Clipboard.setData(ClipboardData(text: code));
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Code copied'))); },
                    child: const Icon(Icons.copy, color: AppColors.textMuted),
                  ),
                ]),
              )),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: () => Share.share('Join me on the app! Use my referral code $code for rewards.'),
                child: Container(padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.share, color: Colors.white)),
              ),
            ]),
          ]),
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('History', style: AppText.h2),
            refs.maybeWhen(data: (l) => Text('Total: ${l.length}', style: AppText.muted), orElse: () => const Text('')),
          ]),
        ),
        Row(children: [const SizedBox(width: 16), _tabBtn('Successful', 'successful'), const SizedBox(width: 20), _tabBtn('Pending', 'pending')]),
        const SizedBox(height: 12),
        refs.maybeWhen(
          data: (l) => l.isEmpty
              ? const Padding(padding: EdgeInsets.all(30),
                  child: Center(child: Text('No referrals yet', style: TextStyle(color: AppColors.textMuted))))
              : Column(children: l.map((r) => ListTile(title: Text(r.name),
                  trailing: Text('₹${r.earned}', style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.success)))).toList()),
          orElse: () => const Center(child: CircularProgressIndicator()),
        ),
        const SizedBox(height: 30),
      ]),
    );
  }

  Widget _info(String t) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
        child: Text(t, textAlign: TextAlign.center, style: AppText.body),
      );

  Widget _tabBtn(String label, String key) => GestureDetector(
        onTap: () => setState(() => _tab = key),
        child: Column(children: [
          Text(label, style: TextStyle(fontWeight: FontWeight.w700, color: _tab == key ? AppColors.textDark : AppColors.textMuted)),
          if (_tab == key) Container(margin: const EdgeInsets.only(top: 4), height: 2, width: 80, color: AppColors.primary),
        ]),
      );
}
