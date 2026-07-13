import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/content_models.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/providers.dart';

class AllTipsScreen extends ConsumerWidget {
  const AllTipsScreen({super.key});

  void _open(Tip t) {
    if (t.videoUrl.isNotEmpty) {
      launchUrl(Uri.parse(t.videoUrl), mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(tipsProvider('tips'));
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: AppColors.textDark),
        title: Text('Tips & Tricks',
            style: AppText.h3.copyWith(color: AppColors.primary)),
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (list) {
          if (list.isEmpty) {
            return const Center(
              child: Text('No tips yet',
                  style: TextStyle(color: AppColors.textMuted)),
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.75,
            ),
            itemCount: list.length,
            itemBuilder: (_, i) => _tipCard(context, list[i]),
          );
        },
      ),
    );
  }

  Widget _tipCard(BuildContext context, Tip t) => GestureDetector(
        onTap: () => _open(t),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(fit: StackFit.expand, children: [
            // Cover image
            t.thumbnail.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: t.thumbnail,
                    fit: BoxFit.cover,
                    placeholder: (_, __) =>
                        Container(color: AppColors.primarySoft),
                    errorWidget: (_, __, ___) =>
                        Container(color: AppColors.primarySoft),
                  )
                : Container(
                    color: AppColors.primarySoft,
                    child: const Icon(Icons.play_circle_outline,
                        color: AppColors.primary, size: 48),
                  ),
            // Dark gradient at bottom
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 60,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black87],
                  ),
                ),
              ),
            ),
            // Play button centered
            const Center(
              child: CircleAvatar(
                radius: 22,
                backgroundColor: Colors.white,
                child:
                    Icon(Icons.play_arrow, color: AppColors.primary, size: 26),
              ),
            ),
          ]),
        ),
      );
}
