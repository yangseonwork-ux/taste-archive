import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/brand_mark.dart';
import '../../core/widgets/recipe_card.dart';
import '../../core/widgets/section_heading.dart';
import '../../core/widgets/taste_card.dart';
import '../../domain/models/taste_tag.dart';
import '../../state/app_scope.dart';
import '../recipe/recipe_detail_screen.dart';
import '../taste_detail/taste_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final recent = state.tastes.take(3).toList();
    final profile = state.tasteProfile;
    final recommendations = state.recommendations();
    final topTags = profile.favoriteFlavorIds.map(TasteTags.byId).toList();

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          titleSpacing: 20,
          title: Row(
            children: [
              const BrandMark(size: 31),
              const SizedBox(width: 10),
              Text('TASTE ARCHIVE',
                  style: AppTheme.english(size: 14, weight: FontWeight.w700)),
            ],
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 112),
          sliver: SliverList.list(
            children: [
              Text('Good morning.',
                  style: AppTheme.english(size: 30, weight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text('오늘은 어떤 맛을 간직하고 싶나요?',
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(color: AppColors.secondaryText)),
              const SizedBox(height: 30),
              const SectionHeading(
                  title: 'Your Taste', description: '기록에서 발견한 현재의 취향'),
              const SizedBox(height: 12),
              _TasteInsightCard(tags: topTags, total: state.tastes.length),
              const SizedBox(height: 30),
              const SectionHeading(
                  title: 'Recent Tastes', description: '최근 기록한 맛의 순간'),
              const SizedBox(height: 12),
              SizedBox(
                height: 325,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: recent.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, index) => SizedBox(
                    width: 264,
                    child: TasteCard(
                      entry: recent[index],
                      compact: true,
                      onLoved: () => state.toggleLoved(recent[index]),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) =>
                                TasteDetailScreen(entry: recent[index])),
                      ),
                    ),
                  ),
                ),
              ),
              if (recommendations.isNotEmpty) ...[
                const SizedBox(height: 30),
                const SectionHeading(
                    title: 'For You', description: '내 취향을 바탕으로 고른 오늘의 추천'),
                const SizedBox(height: 12),
                RecipeCard(
                  recipe: recommendations.first.recipe,
                  reason: recommendations.first.reasons.first,
                  saved: state.wantsToMake(recommendations.first.recipe.id),
                  onSave: () =>
                      state.toggleWantToMake(recommendations.first.recipe.id),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => RecipeDetailScreen(
                        result: recommendations.first,
                      ),
                    ),
                  ),
                  width: double.infinity,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _TasteInsightCard extends StatelessWidget {
  const _TasteInsightCard({required this.tags, required this.total});
  final List<TasteTag> tags;
  final int total;

  @override
  Widget build(BuildContext context) {
    final names = tags.take(2).map((tag) => tag.label).join(' + ');
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: const BoxDecoration(
                color: Color(0xFFF1D8D3), shape: BoxShape.circle),
            child: const Icon(Icons.auto_awesome_rounded,
                color: AppColors.primary),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(names.isEmpty ? '첫 취향을 발견해보세요' : '$names 조합을 좋아해요',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 5),
                Text(
                  total < 3
                      ? '조금만 더 기록하면 취향 패턴이 보여요.'
                      : '$total개의 기록에서 반복되는 맛이에요.',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: AppColors.secondaryText),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios_rounded,
              size: 17, color: AppColors.secondaryText),
        ],
      ),
    );
  }
}
