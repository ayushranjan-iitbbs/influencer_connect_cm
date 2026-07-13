import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/content_models.dart';
import '../../../providers/providers.dart';
import '../../inhacks/inhack_detail_screen.dart';
import '../../inhacks/all_inhacks_screen.dart';

class TipsCarousel extends ConsumerWidget {
  final String section;
  final bool grid;
  const TipsCarousel({super.key, required this.section, this.grid = false});

  void _open(BuildContext context, Tip t, int index) {
    final isVideoCard =
        section == 'inhacks' && (index + 1) % 4 == 0 && t.videoUrl.isNotEmpty;
    if (isVideoCard) {
      launchUrl(Uri.parse(t.videoUrl), mode: LaunchMode.externalApplication);
    } else if (t.content.isNotEmpty || section == 'inhacks') {
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => InhackDetailScreen(tip: t)));
    } else if (t.videoUrl.isNotEmpty) {
      launchUrl(Uri.parse(t.videoUrl), mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(tipsProvider(section));
    return async.maybeWhen(
      data: (list) {
        if (list.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Text('Content coming soon',
                style: TextStyle(color: AppColors.textMuted)),
          );
        }
        if (grid) {
          if (section == 'inhacks') {
            final visible = list.length > 3 ? 3 : list.length;
            final itemCount = visible + (list.length > 3 ? 1 : 0);
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: itemCount,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.4),
                itemBuilder: (_, i) {
                  if (list.length > 3 && i == visible) {
                    return _viewAllCard(context, list);
                  }
                  return _card(context, list[i], i, tall: false);
                },
              ),
            );
          }
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: list.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.55),
              itemBuilder: (_, i) => _card(context, list[i], i, tall: false),
            ),
          );
        }
        return SizedBox(
          height: 200,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, i) => SizedBox(
                width: 150, child: _card(context, list[i], i, tall: true)),
          ),
        );
      },
      orElse: () => const SizedBox(
          height: 200, child: Center(child: CircularProgressIndicator())),
    );
  }

  Widget _card(BuildContext context, Tip t, int index, {bool tall = false}) {
    final isBlog = t.content.isNotEmpty || section == 'inhacks';
    final isVideoCard =
        section == 'inhacks' && (index + 1) % 4 == 0 && t.videoUrl.isNotEmpty;
    return GestureDetector(
      onTap: () => _open(context, t, index),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(9),
        child: Stack(fit: StackFit.expand, children: [
          if (t.thumbnail.isNotEmpty)
            CachedNetworkImage(
              imageUrl: t.thumbnail,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(color: AppColors.primarySoft),
              errorWidget: (_, __, ___) => _fallback(),
            )
          else
            _fallback(),
          Positioned(
            top: 10,
            right: 10,
            child: CircleAvatar(
              radius: 14,
              backgroundColor: Colors.white,
              child: Icon(
                  isVideoCard
                      ? Icons.play_arrow
                      : (isBlog ? Icons.article_outlined : Icons.play_arrow),
                  color: AppColors.primary,
                  size: 16),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _viewAllCard(BuildContext context, List<Tip> items) => GestureDetector(
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => AllInhacksScreen(tips: items))),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(9),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.grid_view_rounded,
                    size: 28, color: AppColors.primary),
                SizedBox(height: 10),
                Text('View all',
                    style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark)),
                SizedBox(height: 6),
                Text('Browse all Inhacks',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
              ]),
        ),
      );

  Widget _fallback() => Container(
        decoration: BoxDecoration(gradient: AppColors.primaryGradient),
      );
}
