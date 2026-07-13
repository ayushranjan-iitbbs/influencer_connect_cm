import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../providers/providers.dart';

class WalletScreen extends ConsumerStatefulWidget {
  const WalletScreen({super.key});
  @override
  ConsumerState<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends ConsumerState<WalletScreen> {
  String _tab = 'successful';
  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    final txns = ref.watch(transactionsProvider(_tab));
    return Scaffold(
      appBar: AppBar(leading: const BackButton(), title: Text('Wallet', style: AppText.h2.copyWith(color: AppColors.primary))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(gradient: AppColors.walletGradient, borderRadius: BorderRadius.circular(20)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('In Money', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text('Total Balance', style: TextStyle(color: Colors.white70)),
            Text(Money.inr(user?.walletBalance ?? 0),
                style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            const Text('This money can also be used to purchase inPass (Subscription)',
                style: TextStyle(color: Colors.white70)),
          ]),
        ),
        const SizedBox(height: 14),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, minimumSize: const Size.fromHeight(54),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Withdrawal requires a verified bank/UPI — wire to your payout API.'))),
          child: const Text('Withdraw Money', style: TextStyle(color: Colors.white, fontSize: 16)),
        ),
        const SizedBox(height: 20),
        Text('Transactions', style: AppText.h3),
        const SizedBox(height: 8),
        Row(children: [
          _tabBtn('Successful', 'successful'),
          const SizedBox(width: 20),
          _tabBtn('On Hold', 'on_hold'),
        ]),
        const SizedBox(height: 16),
        txns.maybeWhen(
          data: (list) => list.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 60),
                  child: Column(children: [
                    Icon(Icons.receipt_long, size: 48, color: AppColors.border),
                    SizedBox(height: 12),
                    Text('No transactions yet', style: TextStyle(color: AppColors.textMuted, fontSize: 18)),
                  ]),
                )
              : Column(children: list.map((t) => ListTile(
                    title: Text(t.title),
                    subtitle: Text(Dates.pretty(t.date)),
                    trailing: Text(Money.inr(t.amount), style: const TextStyle(fontWeight: FontWeight.w700)),
                  )).toList()),
          orElse: () => const Center(child: CircularProgressIndicator()),
        ),
      ]),
    );
  }

  Widget _tabBtn(String label, String key) => GestureDetector(
        onTap: () => setState(() => _tab = key),
        child: Column(children: [
          Text(label, style: TextStyle(fontWeight: FontWeight.w700, color: _tab == key ? AppColors.textDark : AppColors.textMuted)),
          if (_tab == key) Container(margin: const EdgeInsets.only(top: 4), height: 2, width: 60, color: AppColors.primary),
        ]),
      );
}
