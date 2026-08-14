import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/section_heading.dart';
import '../../core/widgets/taste_tag_chip.dart';
import '../../domain/models/taste_tag.dart';
import '../../state/app_scope.dart';

class TasteProfileScreen extends StatelessWidget {
  const TasteProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final profile = state.tasteProfile;
    final flavors = profile.favoriteFlavorIds.map(TasteTags.byId).toList();
    final textures = profile.favoriteTextureIds.map(TasteTags.byId).toList();
    final topFlavor = flavors.isEmpty ? null : flavors.first;

    return Scaffold(
      appBar: AppBar(
          title: Text('Your Taste',
              style: AppTheme.english(size: 21, weight: FontWeight.w700))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFF1D8D3),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.auto_awesome_rounded,
                    color: AppColors.primary, size: 30),
                const SizedBox(height: 18),
                Text(
                  topFlavor == null
                      ? '첫 번째 취향을 기다리고 있어요.'
                      : '${topFlavor.koreanLabel} 맛을 중심으로\n부드러운 조합을 자주 좋아해요.',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 10),
                Text(
                  '${state.tastes.length}개의 Taste와 ${state.madeRecords.length}개의 Made 기록을 바탕으로 했어요.',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: AppColors.secondaryText),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          const SectionHeading(
              title: 'Favorite Flavors', description: '기록에서 자주 나타난 맛'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 9,
            runSpacing: 10,
            children: flavors
                .map((tag) =>
                    TasteTagChip(tag: tag, variant: TasteTagVariant.analytical))
                .toList(),
          ),
          const SizedBox(height: 30),
          const SectionHeading(
              title: 'Favorite Textures', description: '만족도가 높았던 식감'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 9,
            runSpacing: 10,
            children: textures
                .map((tag) =>
                    TasteTagChip(tag: tag, variant: TasteTagVariant.texture))
                .toList(),
          ),
          const SizedBox(height: 30),
          const SectionHeading(
              title: 'Favorite Combinations',
              description: '함께 나타날 때 특히 좋았던 조합'),
          const SizedBox(height: 12),
          if (profile.favoriteCombinations.isEmpty)
            Text('조금 더 기록하면 좋아하는 조합이 보여요.',
                style: Theme.of(context).textTheme.bodyMedium)
          else
            ...profile.favoriteCombinations.map((combo) {
              final ids = combo.split('+');
              final label =
                  ids.map((id) => TasteTags.byId(id).label).join(' + ');
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(children: [
                  const Icon(Icons.join_inner_rounded,
                      color: AppColors.primary),
                  const SizedBox(width: 12),
                  Text(label,
                      style:
                          AppTheme.english(size: 14, weight: FontWeight.w600)),
                ]),
              );
            }),
          const SizedBox(height: 20),
          Text(
            'Taste Profile은 태그 개수만 세지 않고 Loved, 만족도, Want to Make, Made 기록을 함께 반영합니다.',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: AppColors.secondaryText),
          ),
        ],
      ),
    );
  }
}
