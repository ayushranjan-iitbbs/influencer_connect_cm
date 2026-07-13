import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/content_models.dart';
import 'inhack_detail_screen.dart';

class AllInhacksScreen extends StatelessWidget {
  final List<Tip> tips;
  const AllInhacksScreen({super.key, required this.tips});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        leading: const BackButton(),
        title: Text('All Inhacks',
            style: AppText.h3.copyWith(color: AppColors.primary)),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: tips.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, index) {
          final tip = tips[index];
          return GestureDetector(
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => InhackDetailScreen(tip: tip))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: tip.thumbnail.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: tip.thumbnail,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: 200,
                          placeholder: (_, __) =>
                              Container(color: AppColors.primarySoft),
                          errorWidget: (_, __, ___) =>
                              Container(color: AppColors.primarySoft),
                        )
                      : Container(
                          width: double.infinity,
                          height: 200,
                          decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient),
                          child: const Icon(Icons.article_outlined,
                              color: Colors.white, size: 40),
                        ),
                ),
                const SizedBox(height: 12),
                Text(
                  tip.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.h3.copyWith(fontSize: 14),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
