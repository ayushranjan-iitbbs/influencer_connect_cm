import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/config/app_config.dart';
import '../../core/constants/app_enums.dart';
import '../../providers/providers.dart';
import '../../widgets/animations.dart';

final _reelsProvider = StreamProvider<List<String>>((ref) {
  final uid = ref.watch(sessionUidProvider);
  if (uid == null) return Stream.value([]);
  return ref.read(firestoreServiceProvider).reels(uid);
});

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    final isAdmin = ref.watch(isAdminProvider);
    if (user == null)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final igConnected = user.igUserId != null && user.igUserId!.isNotEmpty;
    final bottomSpace = 66 + 16 + MediaQuery.of(context).padding.bottom + 12;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: ListView(padding: EdgeInsets.only(bottom: bottomSpace), children: [
        Container(
          padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 8, bottom: 20),
          decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                if (isAdmin)
                  IconButton(
                    tooltip: 'Admin Panel',
                    onPressed: () => context.push('/admin'),
                    icon: const Icon(Icons.admin_panel_settings,
                        color: Colors.white),
                  ),
                IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.share, color: Colors.white)),
                IconButton(
                    onPressed: () => context.push('/settings'),
                    icon: const Icon(Icons.menu, color: Colors.white)),
              ]),
            ),
            CircleAvatar(
              radius: 52,
              backgroundColor: Colors.white,
              backgroundImage: user.photoUrl.isNotEmpty
                  ? CachedNetworkImageProvider(user.photoUrl)
                  : null,
              child: user.photoUrl.isEmpty
                  ? Text(user.name.isEmpty ? '?' : user.name[0],
                      style: AppText.display.copyWith(color: AppColors.primary))
                  : null,
            ),
            const SizedBox(height: 12),
            Text(user.name.isEmpty ? 'Your name' : user.name,
                style: AppText.h2.copyWith(color: Colors.white)),
            if (user.location.isNotEmpty)
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.location_on, color: Colors.white70, size: 16),
                Text(user.location,
                    style: const TextStyle(color: Colors.white70)),
              ]),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(20)),
              child: Text(user.role.label,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w700)),
            ),
          ]),
        ),

        // Instagram section: connect first (no dummy stats).
        if (!igConnected)
          FadeSlideIn(child: _connectInstagramCard(context, ref, user.uid))
        else
          FadeSlideIn(child: _statsCard(context, ref, user)),

        const SizedBox(height: 16),
        if (user.category.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                    color: AppColors.indigo,
                    borderRadius: BorderRadius.circular(10)),
                child: Text(user.category,
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w600)),
              ),
            ),
          ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(spacing: 10, runSpacing: 10, children: [
            _link(context, 'Edit Profile', Icons.edit, '/edit-profile'),
            _link(context, 'Wallet', Icons.account_balance_wallet, '/wallet'),
            _link(context, 'Campaign History', Icons.history, '/history'),
            _link(context, 'Refer & Earn', Icons.card_giftcard, '/refer'),
            _link(context, 'Connections', Icons.handshake, '/connections'),
            if (isAdmin)
              _link(
                  context, 'Admin Panel', Icons.admin_panel_settings, '/admin'),
          ]),
        ),
      ]),
    );
  }

  Widget _connectInstagramCard(
          BuildContext context, WidgetRef ref, String uid) =>
      Transform.translate(
        offset: const Offset(0, -18),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 14)
            ],
          ),
          child: Column(children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [
                  Color(0xFFF58529),
                  Color(0xFFDD2A7B),
                  Color(0xFF8134AF)
                ]),
                borderRadius: BorderRadius.circular(16),
              ),
              child:
                  const Icon(Icons.camera_alt, color: Colors.white, size: 28),
            ),
            const SizedBox(height: 14),
            Text('Connect your Instagram', style: AppText.h3),
            const SizedBox(height: 6),
            Text(
                'Link your account to show real followers, reach & reels — just like your public profile.',
                textAlign: TextAlign.center,
                style: AppText.muted),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.link, color: Colors.white),
                label: const Text('Connect Instagram',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w700)),
                onPressed: () async {
                  // Real Instagram Business Login if Meta is configured...
                  final launched =
                      await ref.read(metaServiceProvider).launchConnect(uid);
                  // ...otherwise let them enter their handle so nothing is dummy.
                  if (!launched && context.mounted)
                    _connectDialog(context, ref, uid);
                },
              ),
            ),
            const SizedBox(height: 8),
            const Text(
                'Uses Official Meta APIs • Requires Meta App Review to go live',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
          ]),
        ),
      );

  void _connectDialog(BuildContext context, WidgetRef ref, String uid) {
    final handle = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Connect Instagram'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text(
              'Enter your Instagram username to link. Live insights sync once your Meta app is approved.',
              style: TextStyle(fontSize: 13)),
          const SizedBox(height: 12),
          TextField(
              controller: handle,
              decoration: const InputDecoration(
                  prefixText: '@ ', hintText: 'username')),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (handle.text.trim().isEmpty) return;
              await ref.read(authServiceProvider).updateUser(uid, {
                'igUserId': handle.text.trim().replaceAll('@', ''),
                'igConnectedAt': DateTime.now(),
              });
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Connect'),
          ),
        ],
      ),
    );
  }

  Widget _statsCard(BuildContext context, WidgetRef ref, dynamic user) {
    final reels = ref.watch(_reelsProvider);
    return Transform.translate(
      offset: const Offset(0, -18),
      child: Column(children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 12)
              ]),
          child:
              Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            _stat(_fmt(user.followers), 'Followers'),
            _stat(
                user.engagementRate == 0
                    ? '—'
                    : '${user.engagementRate.toStringAsFixed(0)}%',
                'Engagement'),
            _stat(user.avgReach == 0 ? '—' : user.avgReach.toString(),
                'Avg Reach'),
            _stat(user.avgLikes == 0 ? '—' : user.avgLikes.toString(),
                'Avg Likes'),
          ]),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            const Icon(Icons.camera_alt, color: AppColors.primary, size: 18),
            const SizedBox(width: 6),
            Expanded(child: Text('@${user.igUserId}', style: AppText.label)),
            TextButton.icon(
              onPressed: () => _confirmDisconnectDialog(context, ref, user.uid),
              icon: const Icon(Icons.link_off, size: 16),
              label: const Text('Disconnect'),
            ),
          ]),
        ),
        if (user.followers == 0)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text('Insights pending Meta review',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
            ),
          ),
        const SizedBox(height: 12),
        reels.maybeWhen(
          data: (list) => list.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('Reels will appear here once insights sync.',
                      style: AppText.muted, textAlign: TextAlign.center))
              : GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: list.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 6,
                      mainAxisSpacing: 6,
                      childAspectRatio: 0.62),
                  itemBuilder: (_, i) => ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: CachedNetworkImage(
                        imageUrl: list[i], fit: BoxFit.cover),
                  ),
                ),
          orElse: () => const Center(child: CircularProgressIndicator()),
        ),
      ]),
    );
  }

  Future<void> _disconnectInstagram(
      BuildContext context, WidgetRef ref, String uid) async {
    await ref.read(authServiceProvider).updateUser(uid, {
      'igUserId': FieldValue.delete(),
      'igConnected': false,
      'igSyncedAt': FieldValue.delete(),
      'followers': 0,
      'engagementRate': 0.0,
      'avgReach': 0,
      'avgLikes': 0,
      'mediaCount': 0,
    });
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Instagram disconnected')),
      );
    }
  }

  void _confirmDisconnectDialog(
      BuildContext context, WidgetRef ref, String uid) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Disconnect Instagram'),
        content: const Text(
            'This will remove the linked Instagram account from your profile and clear the current insights.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              await _disconnectInstagram(context, ref, uid);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Disconnect'),
          ),
        ],
      ),
    );
  }

  Widget _stat(String v, String l) => Column(children: [
        Text(v, style: AppText.h3),
        Text(l,
            textAlign: TextAlign.center,
            style: AppText.muted.copyWith(fontSize: 11)),
      ]);

  Widget _link(BuildContext context, String t, IconData i, String r) =>
      PressScale(
        onTap: () => context.push(r),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(i, size: 18, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(t),
          ]),
        ),
      );

  String _fmt(int n) =>
      n == 0 ? '—' : (n >= 1000 ? '${(n / 1000).toStringAsFixed(2)}K' : '$n');
}
