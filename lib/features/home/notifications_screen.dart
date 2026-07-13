import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../providers/providers.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.watch(sessionUidProvider);
    final notificationsAsync = ref.watch(notificationsProvider);
    final readIdsAsync = uid == null
        ? const AsyncValue.data(<String>{})
        : ref.watch(notificationReadIdsProvider(uid));

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        leading: const BackButton(),
        title: Text('Notifications',
            style: AppText.h2.copyWith(color: AppColors.primary)),
        actions: [
          TextButton(
            onPressed: uid == null
                ? null
                : () async {
                    final list = notificationsAsync.valueOrNull ??
                        const <Map<String, dynamic>>[];
                    for (final n in list) {
                      final id = (n['id'] ?? '').toString();
                      if (id.isEmpty) continue;
                      await ref
                          .read(firestoreServiceProvider)
                          .markNotificationRead(uid, id);
                    }
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Marked all as read')),
                      );
                    }
                  },
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: notificationsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            Center(child: Text('Failed to load notifications: $e')),
        data: (list) {
          if (list.isEmpty) {
            return const Center(
              child: Text('No notifications yet',
                  style: TextStyle(color: AppColors.textMuted)),
            );
          }
          final readIds = readIdsAsync.valueOrNull ?? const <String>{};
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final n = list[i];
              final id = (n['id'] ?? '').toString();
              final title = (n['title'] ?? 'Notification').toString();
              final body = (n['body'] ?? '').toString();
              final createdAt = n['createdAt'];
              final unread = id.isNotEmpty && !readIds.contains(id);
              return InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () async {
                  if (uid != null && id.isNotEmpty) {
                    await ref
                        .read(firestoreServiceProvider)
                        .markNotificationRead(uid, id);
                  }
                  if (context.mounted) {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text(title),
                        content: Text(body.isEmpty ? 'No details' : body),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('Close')),
                        ],
                      ),
                    );
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: unread ? AppColors.primary : AppColors.border),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 2),
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color:
                              unread ? AppColors.primary : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title,
                                style: AppText.h3.copyWith(fontSize: 14)),
                            if (body.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                body,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style:
                                    const TextStyle(color: AppColors.textMuted),
                              ),
                            ],
                            const SizedBox(height: 8),
                            Text(_fmtTime(createdAt),
                                style: AppText.muted.copyWith(fontSize: 11)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _fmtTime(dynamic ts) {
    final d = (ts is Timestamp) ? ts.toDate() : null;
    if (d == null) return 'Just now';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year} ${two(d.hour)}:${two(d.minute)}';
  }
}
