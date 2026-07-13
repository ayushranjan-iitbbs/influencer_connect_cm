import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/application.dart';
import '../../providers/providers.dart';
import '../../widgets/animations.dart';
import '../../widgets/primary_button.dart';

class ApplicantsScreen extends ConsumerWidget {
  const ApplicantsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final apps = ref.watch(applicationsForOwnerProvider);
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
          leading: const BackButton(),
          title: Text('Applicants',
              style: AppText.h2.copyWith(color: AppColors.primary))),
      body: apps.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) => list.isEmpty
            ? const Center(
                child: Text(
                    'No applications yet.\nCreators who apply to your campaigns show here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textMuted)))
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) => FadeSlideIn(
                  delay: Duration(milliseconds: 40 * i),
                  child: _ApplicantCard(app: list[i]),
                ),
              ),
      ),
    );
  }
}

class _ApplicantCard extends ConsumerWidget {
  final Application app;
  const _ApplicantCard({required this.app});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liveCreator =
        ref.watch(userByUidProvider(app.creatorUid)).valueOrNull;
    final c = {
      ...app.creator,
      if (liveCreator != null) ...{
        'uid': liveCreator.uid,
        'name': liveCreator.name,
        'photoUrl': liveCreator.photoUrl,
        'category': liveCreator.category,
        'location': liveCreator.location,
        'igUserId': liveCreator.igUserId ?? '',
        'followers': liveCreator.followers,
        'engagementRate': liveCreator.engagementRate,
        'avgReach': liveCreator.avgReach,
        'avgLikes': liveCreator.avgLikes,
        'bio': liveCreator.bio,
      },
    };
    final followers = (c['followers'] ?? 0);
    final eng = (c['engagementRate'] ?? 0);
    final selected = app.status == 'selected' || app.status == 'connected';
    final rejected = app.status == 'rejected';
    return Container(
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12)
          ]),
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CircleAvatar(
              radius: 26,
              backgroundColor: AppColors.primarySoft,
              backgroundImage: (c['photoUrl'] ?? '').isNotEmpty
                  ? CachedNetworkImageProvider(c['photoUrl'])
                  : null,
              child: (c['photoUrl'] ?? '').isEmpty
                  ? Text(
                      (c['name'] ?? '?').toString().isEmpty
                          ? '?'
                          : c['name'][0],
                      style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold))
                  : null),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(
                    c['name']?.toString().isNotEmpty == true
                        ? c['name']
                        : 'Creator',
                    style: AppText.h3),
                Text(
                    '${c['category'] ?? ''} ${c['location'] != null && c['location'] != '' ? "• ${c['location']}" : ''}',
                    style: AppText.muted),
                if ((c['igUserId'] ?? '').toString().isNotEmpty)
                  Text('@${c['igUserId']}',
                      style: const TextStyle(
                          color: AppColors.primary, fontSize: 12)),
              ])),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
                color: (selected
                        ? AppColors.success
                        : (rejected ? AppColors.danger : AppColors.primary))
                    .withOpacity(0.12),
                borderRadius: BorderRadius.circular(20)),
            child: Text(selected ? 'SELECTED' : app.status.toUpperCase(),
                style: TextStyle(
                    color: selected
                        ? AppColors.success
                        : (rejected ? AppColors.danger : AppColors.primary),
                    fontSize: 10,
                    fontWeight: FontWeight.w800)),
          ),
        ]),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
              color: AppColors.bg, borderRadius: BorderRadius.circular(12)),
          child:
              Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            _stat(_fmt(followers), 'Followers'),
            _stat(
                eng == 0
                    ? '—'
                    : '${eng is double ? eng.toStringAsFixed(1) : eng}%',
                'Engagement'),
            _stat((c['avgReach'] ?? 0) == 0 ? '—' : _fmt(c['avgReach']),
                'Avg Reach'),
            _stat((c['avgLikes'] ?? 0) == 0 ? '—' : _fmt(c['avgLikes']),
                'Avg Likes'),
          ]),
        ),
        const SizedBox(height: 6),
        Text('Applied to: ${app.campaignTitle}',
            style: AppText.muted.copyWith(fontSize: 12)),
        if (app.note.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text('“${app.note}”',
              style:
                  const TextStyle(fontStyle: FontStyle.italic, fontSize: 13)),
        ],
        const SizedBox(height: 12),
        if (!selected && !rejected)
          Row(children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _rejectCreator(context, ref),
                child: const Text('Reject'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: PrimaryButton(
                label: 'Select Creator',
                onTap: () => _selectCreator(context, ref),
              ),
            ),
          ])
        else if (selected)
          Row(children: const [
            Icon(Icons.check_circle, color: AppColors.success, size: 18),
            SizedBox(width: 6),
            Text('Selected — visible in Connections & campaign details',
                style: TextStyle(color: AppColors.success)),
          ])
        else
          Row(children: const [
            Icon(Icons.cancel, color: AppColors.danger, size: 18),
            SizedBox(width: 6),
            Text('Rejected', style: TextStyle(color: AppColors.danger)),
          ]),
      ]),
    );
  }

  Future<void> _selectCreator(BuildContext context, WidgetRef ref) async {
    final me = ref.read(currentUserProvider).valueOrNull;
    final brand = {
      'uid': me?.uid,
      'name': me?.businessName.isNotEmpty == true ? me!.businessName : me?.name,
      'photoUrl': me?.photoUrl,
      'role': me?.role.name,
      'mobile': me?.mobile,
    };
    await ref.read(firestoreServiceProvider).decideApplication(
          app: app,
          status: 'selected',
          brandSnapshot: brand,
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Creator selected ✓'),
          backgroundColor: AppColors.success));
    }
  }

  Future<void> _rejectCreator(BuildContext context, WidgetRef ref) async {
    await ref.read(firestoreServiceProvider).decideApplication(
          app: app,
          status: 'rejected',
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Application rejected'),
          backgroundColor: AppColors.danger));
    }
  }

  Widget _stat(String v, String l) => Column(children: [
        Text(v, style: AppText.h3.copyWith(fontSize: 16)),
        Text(l, style: AppText.muted.copyWith(fontSize: 10)),
      ]);
  String _fmt(dynamic n) {
    final v = (n is int) ? n : int.tryParse('$n') ?? 0;
    if (v >= 100000) return '${(v / 100000).toStringAsFixed(1)}L';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return '$v';
  }
}
