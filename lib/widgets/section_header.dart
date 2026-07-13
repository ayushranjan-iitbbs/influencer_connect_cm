import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';

class SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;
  const SectionHeader(this.title, {super.key, this.onSeeAll});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: AppText.h3),
            if (onSeeAll != null)
              GestureDetector(
                onTap: onSeeAll,
                child: Row(children: [
                  Text('See All',
                      style: AppText.label.copyWith(color: AppColors.primary)),
                  const Icon(Icons.chevron_right, color: AppColors.primary, size: 18),
                ]),
              ),
          ],
        ),
      );
}
