import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../providers/providers.dart';
import '../../widgets/animations.dart';
import '../home/chat_thread_screen.dart';

class ConnectionsScreen extends ConsumerWidget {
  const ConnectionsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final myUid = ref.watch(sessionUidProvider);
    final conns = ref.watch(connectionsProvider);
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
          leading: const BackButton(),
          title: Text('Connections',
              style: AppText.h2.copyWith(color: AppColors.primary))),
      body: conns.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) => list.isEmpty
            ? const Center(
                child: Text(
                    'No connections yet.\nWhen a brand and creator agree to work, it shows here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textMuted)))
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) {
                  final cn = list[i];
                  final ownerUid = (cn['ownerUid'] ?? '').toString();
                  final creatorUid = (cn['creatorUid'] ?? '').toString();
                  final iAmBrand = myUid != null && myUid == ownerUid;
                  final otherSnapshot =
                      iAmBrand ? (cn['creator'] ?? {}) : (cn['brand'] ?? {});
                  final otherUid = iAmBrand ? creatorUid : ownerUid;
                  final liveOther = otherUid.isEmpty
                      ? null
                      : ref.watch(userByUidProvider(otherUid)).valueOrNull;
                  final other = {
                    ...Map<String, dynamic>.from(otherSnapshot),
                    if (liveOther != null) ...{
                      'uid': liveOther.uid,
                      'name': liveOther.name,
                      'photoUrl': liveOther.photoUrl,
                      'category': liveOther.category,
                      'location': liveOther.location,
                      'bio': liveOther.bio,
                      'role': liveOther.role.name,
                      'businessName': liveOther.businessName,
                    },
                  };
                  final displayName = (() {
                    final role = (other['role'] ?? '').toString();
                    if (role == 'business' || role == 'agency') {
                      final biz = (other['businessName'] ?? '').toString();
                      if (biz.isNotEmpty) return biz;
                    }
                    final name = (other['name'] ?? '').toString();
                    return name.isNotEmpty
                        ? name
                        : (iAmBrand ? 'Creator' : 'Brand');
                  })();
                  final detailParts = <String>[];
                  final category = (other['category'] ?? '').toString();
                  final location = (other['location'] ?? '').toString();
                  if (category.isNotEmpty) detailParts.add(category);
                  if (location.isNotEmpty) detailParts.add(location);
                  return FadeSlideIn(
                    delay: Duration(milliseconds: 40 * i),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 10)
                          ]),
                      child: Row(children: [
                        CircleAvatar(
                            radius: 26,
                            backgroundColor: AppColors.primarySoft,
                            backgroundImage: (other['photoUrl'] ?? '')
                                    .toString()
                                    .isNotEmpty
                                ? CachedNetworkImageProvider(other['photoUrl'])
                                : null,
                            child: (other['photoUrl'] ?? '').toString().isEmpty
                                ? Text(
                                    (other['name'] ?? '?').toString().isEmpty
                                        ? '?'
                                        : other['name'][0],
                                    style: const TextStyle(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.bold))
                                : null),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text(displayName, style: AppText.h3),
                              Text(
                                  detailParts.isEmpty
                                      ? 'On: ${cn['campaignTitle'] ?? ''}'
                                      : '${detailParts.join(' • ')}\nOn: ${cn['campaignTitle'] ?? ''}',
                                  style: AppText.muted),
                            ])),
                        IconButton(
                          icon:
                              const Icon(Icons.chat, color: AppColors.primary),
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ChatThreadScreen(
                                connection: cn,
                              ),
                            ),
                          ),
                        ),
                      ]),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
