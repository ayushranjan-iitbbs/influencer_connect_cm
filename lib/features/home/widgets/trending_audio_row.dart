import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/providers.dart';

class TrendingAudioRow extends ConsumerWidget {
  const TrendingAudioRow({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(trendingAudioProvider);
    return SizedBox(
      height: 152,
      child: async.maybeWhen(
        data: (list) => list.isEmpty
            ? const Center(
                child: Text('No trending audio yet',
                    style: TextStyle(color: AppColors.textMuted)))
            : ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, i) {
                  final a = list[i];
                  return GestureDetector(
                    onTap: () {
                      if (a.audioUrl.isNotEmpty) {
                        launchUrl(Uri.parse(a.audioUrl),
                            mode: LaunchMode.externalApplication);
                      }
                    },
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Stack(children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: a.cover.isNotEmpty
                                  ? CachedNetworkImage(
                                      imageUrl: a.cover,
                                      width: 120,
                                      height: 120,
                                      fit: BoxFit.cover,
                                      placeholder: (_, __) => Container(
                                          width: 120,
                                          height: 120,
                                          color: AppColors.primarySoft),
                                      errorWidget: (_, __, ___) =>
                                          _fallbackCover())
                                  : _fallbackCover(),
                            ),
                            if (a.audioUrl.isNotEmpty)
                              Positioned(
                                right: 6,
                                bottom: 6,
                                child: Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: const BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle),
                                  child: const Icon(Icons.play_arrow,
                                      color: AppColors.primary, size: 18),
                                ),
                              ),
                          ]),
                          const SizedBox(height: 6),
                          SizedBox(
                              width: 120,
                              child: Text(a.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis)),
                        ]),
                  );
                },
              ),
        orElse: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }

  Widget _fallbackCover() => Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(8)),
        child: const Icon(Icons.music_note, color: Colors.white, size: 40),
      );
}
