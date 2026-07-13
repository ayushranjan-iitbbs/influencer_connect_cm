import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_enums.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../providers/providers.dart';

class PublicProfileScreen extends ConsumerWidget {
  final String userUid;
  final Map<String, dynamic> fallback;

  const PublicProfileScreen({
    super.key,
    required this.userUid,
    this.fallback = const {},
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final live = userUid.trim().isEmpty
        ? null
        : ref.watch(userByUidProvider(userUid)).valueOrNull;

    final role = live?.role.name ?? (fallback['role'] ?? '').toString();
    final isBrand =
        role == UserRole.business.name || role == UserRole.agency.name;

    final displayName = () {
      if (isBrand) {
        final businessName =
            (live?.businessName ?? fallback['businessName'] ?? '')
                .toString()
                .trim();
        if (businessName.isNotEmpty) return businessName;
      }
      final name = (live?.name ?? fallback['name'] ?? '').toString().trim();
      if (name.isNotEmpty) return name;
      return isBrand ? 'Business / Agency' : 'Creator';
    }();

    final photoUrl = (live?.photoUrl ?? fallback['photoUrl'] ?? '').toString();
    final category = isBrand
        ? (live?.businessCategory ?? fallback['businessCategory'] ?? '')
            .toString()
        : (live?.category ?? fallback['category'] ?? '').toString();
    final location = (live?.location ?? fallback['location'] ?? '').toString();
    final bio = (live?.bio ?? fallback['bio'] ?? '').toString();
    final website = (live?.website ?? fallback['website'] ?? '').toString();
    final igHandle = (live?.igUserId ?? fallback['igUserId'] ?? '').toString();

    final followers = live?.followers ?? _toInt(fallback['followers']);
    final engagementRate =
        live?.engagementRate ?? _toDouble(fallback['engagementRate']);
    final avgReach = live?.avgReach ?? _toInt(fallback['avgReach']);
    final avgLikes = live?.avgLikes ?? _toInt(fallback['avgLikes']);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        leading: const BackButton(),
        title: Text('Profile',
            style: AppText.h2.copyWith(color: AppColors.primary)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.04), blurRadius: 10),
              ],
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: AppColors.primarySoft,
                  backgroundImage: photoUrl.isNotEmpty
                      ? CachedNetworkImageProvider(photoUrl)
                      : null,
                  child: photoUrl.isEmpty
                      ? Text(
                          displayName.isEmpty
                              ? '?'
                              : displayName[0].toUpperCase(),
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        )
                      : null,
                ),
                const SizedBox(height: 12),
                Text(displayName, style: AppText.h2),
                const SizedBox(height: 4),
                Text(
                  role.isNotEmpty
                      ? role.toUpperCase()
                      : (isBrand ? 'BRAND' : 'CREATOR'),
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (category.isNotEmpty || location.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    [category, location]
                        .where((e) => e.trim().isNotEmpty)
                        .join(' • '),
                    textAlign: TextAlign.center,
                    style: AppText.muted,
                  ),
                ],
                if (bio.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    bio,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textMuted),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (igHandle.isNotEmpty || website.isNotEmpty)
            _section(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (igHandle.isNotEmpty)
                    _row('Instagram', '@${igHandle.replaceAll('@', '')}'),
                  if (website.isNotEmpty) _row('Website', website),
                ],
              ),
            ),
          if (!isBrand &&
              (followers > 0 ||
                  engagementRate > 0 ||
                  avgReach > 0 ||
                  avgLikes > 0)) ...[
            const SizedBox(height: 12),
            _section(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (followers > 0) _chip('${_fmtCount(followers)} followers'),
                  if (engagementRate > 0)
                    _chip('${engagementRate.toStringAsFixed(1)}% engagement'),
                  if (avgReach > 0) _chip('${_fmtCount(avgReach)} avg reach'),
                  if (avgLikes > 0) _chip('${_fmtCount(avgLikes)} avg likes'),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _section({required Widget child}) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10),
          ],
        ),
        padding: const EdgeInsets.all(14),
        child: child,
      );

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            SizedBox(
              width: 90,
              child: Text(label, style: AppText.muted),
            ),
            Expanded(
              child: Text(
                value,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      );

  Widget _chip(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.bg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(text,
            style: const TextStyle(fontSize: 12, color: AppColors.textDark)),
      );

  int _toInt(dynamic v) => v is int ? v : int.tryParse('$v') ?? 0;

  double _toDouble(dynamic v) =>
      v is num ? v.toDouble() : double.tryParse('$v') ?? 0;

  String _fmtCount(int v) {
    if (v >= 100000) return '${(v / 100000).toStringAsFixed(1)}L';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return '$v';
  }
}
