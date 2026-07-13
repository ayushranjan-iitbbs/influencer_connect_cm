import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../providers/providers.dart';
import 'chat_thread_screen.dart';

class SelectedChatsScreen extends ConsumerWidget {
  const SelectedChatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.watch(sessionUidProvider);
    final async = ref.watch(connectionsProvider);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        leading: const BackButton(),
        title: Text('Selected Campaign Chats',
            style: AppText.h2.copyWith(color: AppColors.primary)),
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Failed to load chats: $e')),
        data: (list) {
          final mine = list
              .where((c) => (c['creatorUid'] ?? '').toString() == (uid ?? ''))
              .toList();
          if (mine.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No selected campaigns yet.\nWhen a business selects you, chats will appear here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted),
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: mine.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final c = mine[i];
              final brand = Map<String, dynamic>.from(c['brand'] ?? {});
              final campaignTitle =
                  (c['campaignTitle'] ?? 'Campaign').toString();
              final brandName = (brand['name'] ?? 'Business/Agency').toString();
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.04), blurRadius: 10),
                  ],
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: AppColors.primarySoft,
                      child: Icon(Icons.chat_bubble_outline,
                          color: AppColors.primary),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(campaignTitle,
                              style: AppText.h3.copyWith(fontSize: 14)),
                          const SizedBox(height: 4),
                          Text('Business: $brandName', style: AppText.muted),
                        ],
                      ),
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ChatThreadScreen(connection: c),
                        ),
                      ),
                      child: const Text('Start Chat'),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
