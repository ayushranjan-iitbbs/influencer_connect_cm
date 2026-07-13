import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/content_models.dart';
import '../../providers/providers.dart';

/// Blog-style detail: Title -> Thumbnail -> Content.
class InhackDetailScreen extends ConsumerWidget {
  final Tip tip;
  const InhackDetailScreen({super.key, required this.tip});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final relatedAsync = ref.watch(tipsProvider('inhacks'));
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(tip.section == 'inhacks' ? 'Inhack' : 'Tip',
            style: AppText.h3.copyWith(color: AppColors.primary)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          // Title
          Text(tip.title,
              style: AppText.h1.copyWith(fontSize: 26, height: 1.2)),
          const SizedBox(height: 16),

          // Thumbnail
          if (tip.thumbnail.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedNetworkImage(
                imageUrl: tip.thumbnail,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                    height: 200,
                    color: AppColors.primarySoft,
                    child: const Center(child: CircularProgressIndicator())),
                errorWidget: (_, __, ___) => Container(
                    height: 160,
                    color: AppColors.primarySoft,
                    child: const Icon(Icons.image,
                        color: AppColors.primary, size: 40)),
              ),
            ),
          if (tip.thumbnail.isNotEmpty) const SizedBox(height: 20),

          // Content
          if (tip.content.isNotEmpty)
            ..._buildContentBlocks(tip.content)
          else
            Text('No content added yet.', style: AppText.muted),

          // Optional watch button if a video link exists
          if (tip.videoUrl.isNotEmpty) ...[
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                icon:
                    const Icon(Icons.play_circle_outline, color: Colors.white),
                label: const Text('Watch video',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w700)),
                onPressed: () => launchUrl(Uri.parse(tip.videoUrl),
                    mode: LaunchMode.externalApplication),
              ),
            ),
          ],

          // Related Articles
          relatedAsync.maybeWhen(
            data: (related) {
              final filtered = related.where((t) => t.id != tip.id).toList();
              if (filtered.isEmpty) return const SizedBox.shrink();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 32),
                  Text('Related Articles',
                      style: AppText.h3.copyWith(fontSize: 18)),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 140,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (_, i) => SizedBox(
                        width: 110,
                        child: GestureDetector(
                          onTap: () => Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  InhackDetailScreen(tip: filtered[i]),
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(9),
                            child: Stack(fit: StackFit.expand, children: [
                              if (filtered[i].thumbnail.isNotEmpty)
                                CachedNetworkImage(
                                  imageUrl: filtered[i].thumbnail,
                                  fit: BoxFit.cover,
                                  placeholder: (_, __) =>
                                      Container(color: AppColors.primarySoft),
                                  errorWidget: (_, __, ___) =>
                                      Container(color: AppColors.primarySoft),
                                )
                              else
                                Container(
                                  decoration: BoxDecoration(
                                      gradient: AppColors.primaryGradient),
                                  child: const Icon(Icons.article_outlined,
                                      color: Colors.white, size: 24),
                                ),
                              Positioned(
                                bottom: 0,
                                left: 0,
                                right: 0,
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.bottomCenter,
                                      end: Alignment.topCenter,
                                      colors: [
                                        Colors.black87,
                                        Colors.transparent
                                      ],
                                    ),
                                  ),
                                  padding: const EdgeInsets.all(8),
                                  child: Text(
                                    filtered[i].title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ),
                            ]),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildContentBlocks(String content) {
    final blocks = <Widget>[];
    final lines = content.split('\n');
    for (final raw in lines) {
      final line = raw.trim();
      if (line.isEmpty) {
        blocks.add(const SizedBox(height: 8));
        continue;
      }
      if (line.startsWith('## ')) {
        blocks.add(Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 4),
          child: Text(line.substring(3).trim(),
              style: AppText.h3
                  .copyWith(fontSize: 18, fontWeight: FontWeight.w800)),
        ));
      } else if (line.startsWith('- ')) {
        blocks.add(Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 2),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Padding(
                padding: EdgeInsets.only(top: 2, right: 8),
                child: Text('•',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
            Expanded(child: _inlineText(line.substring(2).trim())),
          ]),
        ));
      } else {
        blocks.add(Padding(
          padding: const EdgeInsets.only(top: 6, bottom: 6),
          child: _inlineText(line),
        ));
      }
    }
    return blocks;
  }

  Widget _inlineText(String text) {
    final parts = text.split(RegExp(r'(\*\*[^*]+\*\*)'));
    final spans = parts.map((part) {
      if (part.startsWith('**') && part.endsWith('**')) {
        return TextSpan(
            text: part.substring(2, part.length - 2),
            style: const TextStyle(fontWeight: FontWeight.w700));
      }
      return TextSpan(text: part);
    }).toList();
    return RichText(
      text: TextSpan(
          style: AppText.body.copyWith(height: 1.65, fontSize: 15.5),
          children: spans),
    );
  }
}
