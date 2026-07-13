import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/providers.dart';

/// "Jina just bought a collab pass" live social-proof ticker.
class CollabPassBanner extends ConsumerWidget {
  const CollabPassBanner({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.read(firestoreProvider);
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: db
          .collection('activity_feed')
          .orderBy('at', descending: true)
          .limit(1)
          .snapshots(),
      builder: (context, snap) {
        final hasData = snap.hasData && snap.data!.docs.isNotEmpty;
        final name = hasData
            ? (snap.data!.docs.first.data()['name'] ?? 'Someone')
            : 'Jina';
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.primarySoft),
          ),
          child: Row(children: [
            const CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.primarySoft,
                child: Icon(Icons.person, color: AppColors.primary)),
            const SizedBox(width: 12),
            Expanded(
              child: RichText(
                text: TextSpan(
                    style: const TextStyle(
                        color: AppColors.textDark, fontSize: 15),
                    children: [
                      TextSpan(
                          text: '$name ',
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                      const TextSpan(text: 'just bought a collab pass'),
                    ]),
              ),
            ),
            const Icon(Icons.confirmation_num, color: AppColors.gold),
          ]),
        );
      },
    );
  }
}
