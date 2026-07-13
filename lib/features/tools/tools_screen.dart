import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 110),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Text('inTools', style: AppText.h1.copyWith(fontSize: 44, color: AppColors.primary)),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text('A collection of smart tools to automate, create, and scale your presence.',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 16)),
            ),
            const SizedBox(height: 20),
            // Featured Auto-DM
            GestureDetector(
              onTap: () => context.push('/tool/auto-dm'),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)]),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                    Text('Auto-DMs', style: AppText.h3),
                    _chip('Safest', AppColors.success),
                    _chip('Trending', AppColors.gold),
                  ]),
                  const SizedBox(height: 8),
                  const Text('Automatically reply to comments and messages with the safest Auto-DM tool for Instagram.',
                      style: TextStyle(color: AppColors.textMuted)),
                  const SizedBox(height: 8),
                  const Align(alignment: Alignment.bottomRight, child: Icon(Icons.smart_toy, size: 48, color: AppColors.primary)),
                ]),
              ),
            ),
            _sectionTitle('Business Tools'),
            _row(context, [
              _ToolCard('Collab Charges', 'Know what to charge for your next brand Collaboration.', Icons.currency_rupee, '/tool/collab-charges', isNew: true),
              _ToolCard('Invoice Generator', 'Create and share professional invoices in minutes.', Icons.receipt_long, '/tool/invoice', isNew: true),
            ]),
            _sectionTitle('Growth Tools'),
            _row(context, [
              _ToolCard('My Influence', 'Understand your influence and audience strength.', Icons.diamond, '/tool/my-influence'),
              _ToolCard('AI Studio', 'Create Ideas, captions, scripts, and more using AI.', Icons.auto_awesome, '/tool/ai-studio'),
            ]),
            _sectionTitle('Safety Tools'),
            _row(context, [
              _ToolCard('Instagram Health Checker', "Monitor your account's health and status.", Icons.monitor_heart, '/tool/health'),
              _ToolCard('Account Suspended?', 'Get help recovering your suspended Instagram account.', Icons.verified_user, '/tool/recovery'),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _chip(String t, Color c) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(20)),
        child: Text(t, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
      );

  Widget _sectionTitle(String t) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
        child: Text(t, style: AppText.h2),
      );

  Widget _row(BuildContext context, List<_ToolCard> cards) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (var i = 0; i < cards.length; i++) ...[
              Expanded(child: cards[i]),
              if (i == 0) const SizedBox(width: 12),
            ],
          ]),
        ),
      );
}

class _ToolCard extends StatelessWidget {
  final String title, sub, route;
  final IconData icon;
  final bool isNew;
  const _ToolCard(this.title, this.sub, this.icon, this.route, {this.isNew = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(route),
      child: Container(
        constraints: const BoxConstraints(minHeight: 190),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (isNew)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(6)),
              child: const Text('New', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
            ),
          const SizedBox(height: 8),
          Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.h3.copyWith(fontSize: 16)),
          const SizedBox(height: 6),
          Text(sub, maxLines: 3, overflow: TextOverflow.ellipsis, style: AppText.muted),
          const SizedBox(height: 12),
          Align(alignment: Alignment.bottomRight, child: Icon(icon, size: 32, color: AppColors.primaryLight)),
        ]),
      ),
    );
  }
}
