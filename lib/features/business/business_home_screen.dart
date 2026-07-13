import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/utils/image_upload_helper.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/constants/app_enums.dart';
import '../../data/models/campaign.dart';
import '../../providers/providers.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/animations.dart';
import 'campaign_detail_screen.dart';

class BusinessHomeScreen extends ConsumerWidget {
  const BusinessHomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    final mine = ref.watch(myCampaignsProvider);
    final bottomSpace = 66 + 16 + MediaQuery.of(context).padding.bottom + 12;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        bottom: false,
        child:
            ListView(padding: EdgeInsets.only(bottom: bottomSpace), children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
            child: Text(
                'Hi ${user?.name.isNotEmpty == true ? user!.name.split(" ").first : (user?.role.label ?? "there")} 👋',
                style: AppText.h1.copyWith(fontSize: 26)),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text('Post campaigns and hire verified creators.',
                style: TextStyle(color: AppColors.textMuted)),
          ),
          const SizedBox(height: 18),
          FadeSlideIn(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(22)),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Launch a campaign',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    const Text('Reach thousands of creators in minutes.',
                        style: TextStyle(color: Colors.white70)),
                    const SizedBox(height: 16),
                    PrimaryButton(
                      label: 'Post New Campaign',
                      icon: Icons.add,
                      gradient: const LinearGradient(
                          colors: [Colors.white, Color(0xFFF3F0FF)]),
                      textColor: AppColors.primary,
                      onTap: () => _openPostSheet(context, ref),
                    ),
                  ]),
            ),
          ),
          const SizedBox(height: 20),
          if (user?.verified != true)
            GestureDetector(
              onTap: () => context.push('/verify-business'),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: AppColors.gold.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14)),
                child: Row(children: [
                  const Icon(Icons.verified_outlined,
                      color: AppColors.goldDark),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Text(
                          'Verify your ${user?.role.label ?? "business"} to build trust',
                          style: const TextStyle(
                              color: AppColors.goldDark,
                              fontWeight: FontWeight.w600))),
                  const Icon(Icons.chevron_right, color: AppColors.goldDark),
                ]),
              ),
            ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: [
              _action(context, Icons.people_alt, 'Applicants', '/applicants'),
              _action(context, Icons.search, 'Hire', '/hire'),
              _action(context, Icons.handshake, 'Connections', '/connections'),
              _action(context, Icons.smart_toy, 'Auto-DM', '/tool/auto-dm'),
            ]),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text('My Campaigns', style: AppText.h2),
          ),
          const SizedBox(height: 10),
          mine.when(
            loading: () => const Center(
                child: Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator())),
            error: (e, _) =>
                Padding(padding: const EdgeInsets.all(20), child: Text('$e')),
            data: (list) => list.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(30),
                    child: Center(
                        child: Text('No campaigns posted yet',
                            style: TextStyle(color: AppColors.textMuted))))
                : Column(
                    children: list
                        .map((c) => Card(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 6),
                              child: ListTile(
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) =>
                                          CampaignDetailScreen(campaign: c)),
                                ),
                                leading: c.coverImage.isEmpty
                                    ? null
                                    : ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: CachedNetworkImage(
                                            imageUrl: c.coverImage,
                                            width: 48,
                                            height: 48,
                                            fit: BoxFit.cover)),
                                title: Text(c.title),
                                subtitle: Text(
                                    '${c.type == CampaignType.paid ? Money.inr(c.payout) : "Barter"} • ${c.deliverables.join(", ")}'),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete_outline,
                                      color: AppColors.danger),
                                  tooltip: 'Delete campaign',
                                  onPressed: () =>
                                      _confirmDelete(context, ref, c),
                                ),
                              ),
                            ))
                        .toList()),
          ),
        ]),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, Campaign c) {
    showDialog(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: const Text('Delete campaign?'),
        content: Text(
            '"${c.title}" will be permanently removed. This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dCtx),
              child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () async {
              Navigator.pop(dCtx);
              try {
                await ref
                    .read(firestoreServiceProvider)
                    .deleteDoc('campaigns', c.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Campaign deleted'),
                        backgroundColor: AppColors.success),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text('Delete failed: $e'),
                        backgroundColor: AppColors.danger),
                  );
                }
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _action(
          BuildContext context, IconData icon, String label, String route) =>
      Expanded(
        child: GestureDetector(
          onTap: () => context.push(route),
          child: Column(children: [
            Container(
              height: 54,
              width: 54,
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.05), blurRadius: 10)
                  ]),
              child: Icon(icon, color: AppColors.primary),
            ),
            const SizedBox(height: 6),
            Text(label,
                style:
                    const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
          ]),
        ),
      );

  Widget _counter(String label, int value, ValueChanged<int> onChanged) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Expanded(
              child: Text(label,
                  style: const TextStyle(fontWeight: FontWeight.w600))),
          IconButton(
              onPressed: value > 0 ? () => onChanged(value - 1) : null,
              icon: const Icon(Icons.remove_circle_outline)),
          SizedBox(
              width: 26,
              child: Text('$value',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w800))),
          IconButton(
              onPressed: () => onChanged(value + 1),
              icon: const Icon(Icons.add_circle, color: AppColors.primary)),
        ]),
      );

  void _openPostSheet(BuildContext context, WidgetRef ref) {
    final user = ref.read(currentUserProvider).valueOrNull;
    final brand = TextEditingController(
      text: user?.businessName.isNotEmpty == true
          ? user!.businessName
          : (user?.name ?? ''),
    );
    final title = TextEditingController();
    final desc = TextEditingController();
    final payout = TextEditingController();
    var type = CampaignType.paid; // internal gating type
    var isBarter = false; // barter part (for "Paid + Barter" / "Barter")
    var freeProduct = false;
    var coverImage = '';
    var uploadingImage = false;
    var reels = 1;
    var posts = 0;
    var stories = 0;
    var minFollowers = 1000;
    const followerChoices = <int>[0, 1000, 5000, 10000, 25000, 50000, 100000];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                      child: Container(
                          width: 44,
                          height: 4,
                          decoration: BoxDecoration(
                              color: AppColors.border,
                              borderRadius: BorderRadius.circular(2)))),
                  const SizedBox(height: 16),
                  Text('Post a Campaign', style: AppText.h2),
                  const SizedBox(height: 16),
                  TextField(
                      controller: brand,
                      decoration:
                          const InputDecoration(labelText: 'Brand name')),
                  const SizedBox(height: 12),
                  TextField(
                      controller: title,
                      decoration:
                          const InputDecoration(labelText: 'Campaign title')),
                  const SizedBox(height: 12),
                  TextField(
                      controller: desc,
                      maxLines: 2,
                      decoration:
                          const InputDecoration(labelText: 'Description')),
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, children: [
                    ChoiceChip(
                        label: const Text('Paid'),
                        selected: type == CampaignType.paid && !isBarter,
                        onSelected: (_) => setSheet(() {
                              type = CampaignType.paid;
                              isBarter = false;
                            })),
                    ChoiceChip(
                        label: const Text('Barter'),
                        selected: type == CampaignType.barter && isBarter,
                        onSelected: (_) => setSheet(() {
                              type = CampaignType.barter;
                              isBarter = true;
                            })),
                    ChoiceChip(
                        label: const Text('Paid + Barter'),
                        selected: type == CampaignType.paid && isBarter,
                        onSelected: (_) => setSheet(() {
                              type = CampaignType.paid;
                              isBarter = true;
                            })),
                  ]),
                  const SizedBox(height: 12),
                  if (type == CampaignType.paid)
                    TextField(
                        controller: payout,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Payout (₹)')),
                  const SizedBox(height: 16),
                  Text('Deliverables',
                      style: AppText.h3.copyWith(fontSize: 16)),
                  const SizedBox(height: 4),
                  Text('How many of each should the creator post?',
                      style: AppText.muted),
                  const SizedBox(height: 8),
                  _counter('Reels', reels, (v) => setSheet(() => reels = v)),
                  _counter('Posts', posts, (v) => setSheet(() => posts = v)),
                  _counter(
                      'Stories', stories, (v) => setSheet(() => stories = v)),
                  const SizedBox(height: 14),
                  Text('Creator Requirement',
                      style: AppText.h3.copyWith(fontSize: 16)),
                  const SizedBox(height: 4),
                  Text('Minimum followers required', style: AppText.muted),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: followerChoices
                        .map(
                          (v) => ChoiceChip(
                            label: Text(v == 0 ? 'Any' : _followersLabel(v)),
                            selected: minFollowers == v,
                            onSelected: (_) => setSheet(() => minFollowers = v),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Campaign background image',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 10),
                        if (coverImage.isNotEmpty)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: CachedNetworkImage(
                              imageUrl: coverImage,
                              height: 130,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          )
                        else
                          Container(
                            height: 130,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppColors.primarySoft,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Center(
                              child: Text(
                                'Upload an image for the campaign background',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: AppColors.textMuted,
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: uploadingImage
                              ? null
                              : () async {
                                  final uid = ref.read(sessionUidProvider);
                                  if (uid == null) return;
                                  setSheet(() => uploadingImage = true);
                                  try {
                                    final url = await ImageUploadHelper
                                        .pickAndUploadImage(
                                      storagePath:
                                          'campaign-covers/$uid/${DateTime.now().millisecondsSinceEpoch}.jpg',
                                    );
                                    if (url != null) {
                                      setSheet(() => coverImage = url);
                                    } else if (ctx.mounted) {
                                      ScaffoldMessenger.of(ctx).showSnackBar(
                                        const SnackBar(
                                            content: Text('No image selected')),
                                      );
                                    }
                                  } catch (e) {
                                    if (ctx.mounted) {
                                      ScaffoldMessenger.of(ctx).showSnackBar(
                                        SnackBar(
                                            content: Text(
                                                'Image upload failed: $e')),
                                      );
                                    }
                                  } finally {
                                    if (ctx.mounted) {
                                      setSheet(() => uploadingImage = false);
                                    }
                                  }
                                },
                          icon: const Icon(Icons.upload_outlined),
                          label: Text(
                            uploadingImage
                                ? 'Uploading image...'
                                : coverImage.isEmpty
                                    ? 'Upload image'
                                    : 'Change image',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Includes free product'),
                    value: isBarter ? true : freeProduct,
                    onChanged: isBarter
                        ? null
                        : (v) => setSheet(() => freeProduct = v),
                  ),
                  const SizedBox(height: 12),
                  PrimaryButton(
                      label: 'Publish Campaign',
                      onTap: () async {
                        if (title.text.trim().isEmpty) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(
                                content: Text('Please enter a campaign title')),
                          );
                          return;
                        }
                        if (reels == 0 && posts == 0 && stories == 0) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(
                                content: Text('Add at least one deliverable')),
                          );
                          return;
                        }
                        if (coverImage.isEmpty) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(
                                content:
                                    Text('Please upload a campaign image')),
                          );
                          return;
                        }
                        final uid = ref.read(sessionUidProvider)!;
                        final c = Campaign(
                          id: '',
                          brandName: brand.text.trim(),
                          brandLogo: user?.photoUrl ?? '',
                          coverImage: coverImage,
                          title: title.text.trim(),
                          description: desc.text.trim(),
                          type: type,
                          payout: type == CampaignType.paid
                              ? (int.tryParse(payout.text) ?? 0)
                              : 0,
                          freeProduct: isBarter ? true : freeProduct,
                          minFollowers: minFollowers,
                          deliverables: [
                            if (reels > 0) '$reels Reel${reels > 1 ? "s" : ""}',
                            if (posts > 0) '$posts Post${posts > 1 ? "s" : ""}',
                            if (stories > 0)
                              '$stories Stor${stories > 1 ? "ies" : "y"}',
                          ],
                        );
                        await ref
                            .read(firestoreServiceProvider)
                            .postCampaign(c, uid);
                        if (ctx.mounted) {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Campaign published ✓'),
                                  backgroundColor: AppColors.success));
                        }
                      }),
                  const SizedBox(height: 8),
                ]),
          ),
        ),
      ),
    );
  }

  String _followersLabel(int value) {
    if (value >= 100000) return '${(value / 100000).toStringAsFixed(1)}L+';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(0)}K+';
    return '$value+';
  }
}
