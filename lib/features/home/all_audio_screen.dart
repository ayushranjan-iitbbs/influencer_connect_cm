import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/content_models.dart';
import '../../providers/providers.dart';

class AllAudioScreen extends ConsumerWidget {
  const AllAudioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(trendingAudioProvider);
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: AppColors.textDark),
        title: Text('Trending IG Audio',
            style: AppText.h3.copyWith(color: AppColors.primary)),
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (list) {
          if (list.isEmpty) {
            return const Center(
              child: Text('No trending audio yet',
                  style: TextStyle(color: AppColors.textMuted)),
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.85,
            ),
            itemCount: list.length,
            itemBuilder: (_, i) => _audioCard(list[i]),
          );
        },
      ),
    );
  }

  Widget _audioCard(AudioTrack a) => GestureDetector(
        onTap: () {
          if (a.audioUrl.isNotEmpty) {
            launchUrl(Uri.parse(a.audioUrl),
                mode: LaunchMode.externalApplication);
          }
        },
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.07),
                  blurRadius: 12,
                  offset: const Offset(0, 4))
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cover image
              Expanded(
                child: Stack(fit: StackFit.expand, children: [
                  a.cover.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: a.cover,
                          fit: BoxFit.cover,
                          placeholder: (_, __) =>
                              Container(color: AppColors.primarySoft),
                          errorWidget: (_, __, ___) =>
                              Container(color: AppColors.primarySoft),
                        )
                      : Container(
                          color: AppColors.primarySoft,
                          child: const Icon(Icons.music_note,
                              color: AppColors.primary, size: 40),
                        ),
                  // Play button overlay
                  if (a.audioUrl.isNotEmpty)
                    Positioned(
                      right: 8,
                      bottom: 8,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.play_arrow,
                            color: AppColors.primary, size: 18),
                      ),
                    ),
                ]),
              ),
              // Title
              Padding(
                padding: const EdgeInsets.all(10),
                child: Text(
                  a.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark),
                ),
              ),
            ],
          ),
        ),
      );
}
