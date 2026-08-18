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
    final insight = state.tasteInsight;
    final flavors = profile.favoriteFlavorIds.map(TasteTags.byId).toList();
    final textures = profile.favoriteTextureIds.map(TasteTags.byId).toList();
    final insightNames =
        insight.tagIds.map((id) => TasteTags.byId(id).koreanLabel).join(' + ');
    final tasteEvidenceCount =
        state.tastes.where((taste) => taste.madeRecordId == null).length;
    final totalEvidenceCount = tasteEvidenceCount + state.madeRecords.length;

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
                  !insight.hasEvidence
                      ? '첫 번째 취향을 기다리고 있어요.'
                      : insight.isCombination
                          ? '$insightNames 조합이\n반복해서 나타났어요.'
                          : '$insightNames 맛이\n기록에서 자주 나타났어요.',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 10),
                Text(
                  totalEvidenceCount == 0
                      ? '실제 Taste와 Made 기록이 생기면 분석을 시작해요.'
                      : '${insight.evidenceCount}개의 반복 근거 · 전체 $totalEvidenceCount개의 실제 경험을 분석했어요.',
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
              title: 'Favorite Flavors',
              description: '기록·Loved·Made와 저장 행동을 반영한 맛'),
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
            'Taste Profile은 태그 개수만 세지 않고 온보딩 선택, Loved, 만족도, Want to Make, Made 기록을 가중치와 함께 반영합니다. 홈의 반복 횟수는 실제 Taste와 Made 경험만 셉니다.',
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
