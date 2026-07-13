import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../providers/providers.dart';
import '../../widgets/animations.dart';
import '../../widgets/primary_button.dart';

class HireCreatorsScreen extends ConsumerStatefulWidget {
  const HireCreatorsScreen({super.key});
  @override
  ConsumerState<HireCreatorsScreen> createState() => _HireCreatorsScreenState();
}

class _HireCreatorsScreenState extends ConsumerState<HireCreatorsScreen> {
  String? _cat;
  @override
  Widget build(BuildContext context) {
    final creators = ref.watch(creatorsProvider(_cat));
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(leading: const BackButton(),
          title: Text('Hire Creators', style: AppText.h2.copyWith(color: AppColors.primary))),
      body: creators.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) => list.isEmpty
            ? const Center(child: Text('No creators found yet.', style: TextStyle(color: AppColors.textMuted)))
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) => FadeSlideIn(
                  delay: Duration(milliseconds: 30 * i),
                  child: _CreatorCard(c: list[i]),
                ),
              ),
      ),
    );
  }
}

class _CreatorCard extends ConsumerWidget {
  final Map<String, dynamic> c;
  const _CreatorCard({required this.c});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12)]),
      padding: const EdgeInsets.all(14),
      child: Row(children: [
        CircleAvatar(radius: 28, backgroundColor: AppColors.primarySoft,
          backgroundImage: (c['photoUrl'] ?? '').isNotEmpty ? CachedNetworkImageProvider(c['photoUrl']) : null,
          child: (c['photoUrl'] ?? '').isEmpty
              ? Text((c['name'] ?? '?').toString().isEmpty ? '?' : c['name'][0],
                  style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold))
              : null),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(c['name']?.toString().isNotEmpty == true ? c['name'] : 'Creator', style: AppText.h3),
          Text('${c['category'] ?? ''}', style: AppText.muted),
          const SizedBox(height: 6),
          Row(children: [
            _mini('${_fmt(c['followers'])} followers'),
            const SizedBox(width: 8),
            if ((c['engagementRate'] ?? 0) != 0) _mini('${c['engagementRate']}% eng'),
          ]),
        ])),
        const SizedBox(width: 8),
        SizedBox(
          width: 92,
          child: PrimaryButton(label: 'Invite', dense: true, onTap: () => _invite(context, ref)),
        ),
      ]),
    );
  }

  Future<void> _invite(BuildContext context, WidgetRef ref) async {
    final me = ref.read(currentUserProvider).valueOrNull;
    final brand = {
      'uid': me?.uid, 'name': me?.businessName.isNotEmpty == true ? me!.businessName : me?.name,
      'photoUrl': me?.photoUrl, 'role': me?.role.name,
    };
    await ref.read(firestoreServiceProvider).createConnection(
      ownerUid: me!.uid, creatorUid: c['uid'], campaignId: 'direct',
      campaignTitle: 'Direct invite', creator: c, brand: brand,
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Invited! Connection created 🤝'), backgroundColor: AppColors.success));
    }
  }

  Widget _mini(String t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(8)),
        child: Text(t, style: const TextStyle(fontSize: 11, color: AppColors.textDark)),
      );
  String _fmt(dynamic n) {
    final v = (n is int) ? n : int.tryParse('$n') ?? 0;
    if (v >= 100000) return '${(v / 100000).toStringAsFixed(1)}L';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return '$v';
  }
}
