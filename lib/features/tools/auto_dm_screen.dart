import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/application.dart';
import '../../data/models/auto_dm_rule.dart';
import '../../providers/providers.dart';
import '../../widgets/animations.dart';
import '../../widgets/primary_button.dart';

class AutoDmScreen extends ConsumerWidget {
  const AutoDmScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    final rules = ref.watch(autoDmRulesProvider);
    final uid = ref.watch(sessionUidProvider);
    final connected = user?.igConnected == true;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
          leading: const BackButton(),
          title: Text('Auto-DM',
              style: AppText.h2.copyWith(color: AppColors.primary))),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        onPressed: () => _editRule(context, ref, uid!, null),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('New rule', style: TextStyle(color: Colors.white)),
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // Connect banner
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(18)),
          child: Row(children: [
            const Icon(Icons.bolt, color: Colors.white, size: 28),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(
                      connected
                          ? 'Instagram connected'
                          : 'Connect Instagram to activate',
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 15)),
                  const SizedBox(height: 2),
                  Text(
                      connected
                          ? 'Rules run automatically on new comments.'
                          : 'Comment-to-DM automation needs your IG business account.',
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 12)),
                ])),
            if (!connected)
              TextButton(
                onPressed: () async {
                  final ok = await ref
                      .read(metaServiceProvider)
                      .launchConnect(uid ?? '');
                  if (!ok && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text(
                            'Set META_APP_ID & META_REDIRECT_URI to enable. (Requires Meta App Review)')));
                  }
                },
                child: const Text('Connect',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
              ),
          ]),
        ),
        const SizedBox(height: 18),
        Text('Your rules', style: AppText.h3),
        const SizedBox(height: 8),
        rules.when(
          loading: () => const Center(
              child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator())),
          error: (e, _) => Text('$e'),
          data: (list) => list.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 30),
                  child: Center(
                      child: Text('No rules yet. Tap "New rule" to create one.',
                          style: AppText.muted)))
              : Column(
                  children: list
                      .map((r) =>
                          FadeSlideIn(child: _ruleCard(context, ref, uid!, r)))
                      .toList()),
        ),
        const SizedBox(height: 80),
      ]),
    );
  }

  Widget _ruleCard(
          BuildContext context, WidgetRef ref, String uid, AutoDmRule r) =>
      Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)
            ]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(8)),
              child: Text('“${r.triggerKeyword}”',
                  style: const TextStyle(
                      color: AppColors.primary, fontWeight: FontWeight.w700)),
            ),
            const Spacer(),
            Switch(
              value: r.enabled,
              activeColor: AppColors.primary,
              onChanged: (v) => ref
                  .read(firestoreServiceProvider)
                  .saveAutoDmRule(
                      uid,
                      AutoDmRule(
                          id: r.id,
                          enabled: v,
                          triggerKeyword: r.triggerKeyword,
                          postId: r.postId,
                          dmMessage: r.dmMessage,
                          publicReply: r.publicReply)),
            ),
          ]),
          const SizedBox(height: 8),
          Text('DM: ${r.dmMessage}',
              style: AppText.body,
              maxLines: 2,
              overflow: TextOverflow.ellipsis),
          if (r.publicReply.isNotEmpty)
            Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('Reply: ${r.publicReply}',
                    style: AppText.muted,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis)),
          const SizedBox(height: 8),
          Row(children: [
            TextButton.icon(
                onPressed: () => _editRule(context, ref, uid, r),
                icon: const Icon(Icons.edit, size: 16),
                label: const Text('Edit')),
            TextButton.icon(
                onPressed: () => ref
                    .read(firestoreServiceProvider)
                    .deleteAutoDmRule(uid, r.id),
                icon: const Icon(Icons.delete_outline,
                    size: 16, color: AppColors.danger),
                label: const Text('Delete',
                    style: TextStyle(color: AppColors.danger))),
          ]),
        ]),
      );

  void _editRule(
      BuildContext context, WidgetRef ref, String uid, AutoDmRule? existing) {
    final keyword = TextEditingController(text: existing?.triggerKeyword ?? '');
    final dm = TextEditingController(text: existing?.dmMessage ?? '');
    final reply = TextEditingController(text: existing?.publicReply ?? '');
    final postId = TextEditingController(text: existing?.postId ?? '');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: SingleChildScrollView(
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text(existing == null ? 'New Auto-DM rule' : 'Edit rule',
                  style: AppText.h2),
              const SizedBox(height: 16),
              TextField(
                  controller: keyword,
                  decoration: const InputDecoration(
                      labelText: 'Trigger keyword (e.g. LINK)')),
              const SizedBox(height: 12),
              TextField(
                  controller: dm,
                  maxLines: 3,
                  decoration:
                      const InputDecoration(labelText: 'DM message to send')),
              const SizedBox(height: 12),
              TextField(
                  controller: reply,
                  decoration: const InputDecoration(
                      labelText: 'Public comment reply (optional)')),
              const SizedBox(height: 12),
              TextField(
                  controller: postId,
                  decoration: const InputDecoration(
                      labelText: 'Specific post ID (optional, blank = all)')),
              const SizedBox(height: 16),
              PrimaryButton(
                  label: 'Save rule',
                  onTap: () async {
                    if (keyword.text.trim().isEmpty || dm.text.trim().isEmpty)
                      return;
                    await ref.read(firestoreServiceProvider).saveAutoDmRule(
                        uid,
                        AutoDmRule(
                          id: existing?.id ?? '',
                          enabled: existing?.enabled ?? true,
                          triggerKeyword: keyword.text.trim(),
                          postId: postId.text.trim(),
                          dmMessage: dm.text.trim(),
                          publicReply: reply.text.trim(),
                        ));
                    if (ctx.mounted) Navigator.pop(ctx);
                  }),
              const SizedBox(height: 8),
            ])),
      ),
    );
  }
}
