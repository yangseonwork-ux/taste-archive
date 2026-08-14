import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/recipe_card.dart';
import '../../core/widgets/section_heading.dart';
import '../../domain/models/taste_tag.dart';
import '../../state/app_scope.dart';
import '../recipe/recipe_detail_screen.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final results = state.recommendations();
    final topTags = state.tasteProfile.favoriteFlavorIds
        .take(2)
        .map(TasteTags.byId)
        .toList();
    final topNames = topTags.map((tag) => tag.label).join(' + ');

    return CustomScrollView(
      slivers: [
        SliverSafeArea(
          bottom: false,
          sliver: SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 112),
            sliver: SliverList.list(
              children: [
                _ReasonBanner(
                  title: topNames.isEmpty
                      ? 'Your first discovery'
                      : 'Because you like $topNames',
                  description: topNames.isEmpty
                      ? '기록을 시작하면 추천 이유가 더 개인적으로 바뀝니다.'
                      : '저장하고 Loved한 기록에서 자주 나타난 조합이에요.',
                ),
                const SizedBox(height: 28),
                const SectionHeading(
                    title: 'Close to Your Taste',
                    description: '내가 좋아하는 맛과 가까운 추천'),
                const SizedBox(height: 12),
                ...results.take(3).map(
                      (result) => Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: RecipeCard(
                          width: double.infinity,
                          recipe: result.recipe,
                          reason: result.reasons.first,
                          saved: state.wantsToMake(result.recipe.id),
                          onSave: () =>
                              state.toggleWantToMake(result.recipe.id),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) =>
                                    RecipeDetailScreen(result: result)),
                          ),
                        ),
                      ),
                    ),
                if (results.length > 3) ...[
                  const SizedBox(height: 14),
                  const SectionHeading(
                      title: 'A Little Different',
                      description: '익숙한 취향에서 한 걸음 확장한 조합'),
                  const SizedBox(height: 12),
                  RecipeCard(
                    width: double.infinity,
                    recipe: results.last.recipe,
                    reason: '좋아하는 맛 하나와 새로운 맛을 함께 담았어요',
                    saved: state.wantsToMake(results.last.recipe.id),
                    onSave: () =>
                        state.toggleWantToMake(results.last.recipe.id),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) =>
                              RecipeDetailScreen(result: results.last)),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ReasonBanner extends StatelessWidget {
  const _ReasonBanner({required this.title, required this.description});
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF1D8D3),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome_rounded,
              color: AppColors.primary, size: 30),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: AppTheme.english(size: 16, weight: FontWeight.w700)),
                const SizedBox(height: 5),
                Text(description,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: AppColors.secondaryText)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
