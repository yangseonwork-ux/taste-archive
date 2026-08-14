import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/asset_or_file_image.dart';
import '../../core/widgets/section_heading.dart';
import '../../core/widgets/taste_tag_chip.dart';
import '../../domain/models/taste_profile.dart';
import '../../domain/models/taste_tag.dart';
import '../../state/app_scope.dart';
import '../made/made_it_screen.dart';

class RecipeDetailScreen extends StatelessWidget {
  const RecipeDetailScreen({super.key, required this.result});
  final RecommendationResult result;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final recipe = result.recipe;
    final saved = state.wantsToMake(recipe.id);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 360,
            pinned: true,
            actions: [
              IconButton(
                onPressed: () => state.toggleWantToMake(recipe.id),
                tooltip: saved ? 'Want to Make에서 제거' : 'Want to Make에 저장',
                icon: Icon(
                    saved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    color: saved ? AppColors.primary : AppColors.text),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
                background: AssetOrFileImage(path: recipe.imagePath)),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 120),
            sliver: SliverList.list(
              children: [
                Text(recipe.name,
                    style: AppTheme.english(size: 27, weight: FontWeight.w700)),
                const SizedBox(height: 7),
                Text(recipe.koreanDescription,
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(color: AppColors.secondaryText)),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ...recipe.flavorTagIds
                        .take(3)
                        .map((id) => TasteTagChip(tag: TasteTags.byId(id))),
                    _MetaChip(
                        icon: Icons.schedule_rounded,
                        label: '${recipe.cookingTimeMinutes} min'),
                    _MetaChip(
                        icon: Icons.signal_cellular_alt_rounded,
                        label: recipe.difficulty.label),
                  ],
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1D8D3),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Why This Fits',
                          style: AppTheme.english(
                              size: 15, weight: FontWeight.w700)),
                      const SizedBox(height: 7),
                      ...result.reasons.map((reason) => Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text('• $reason',
                                style: Theme.of(context).textTheme.bodySmall),
                          )),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                const SectionHeading(
                    title: 'Ingredients', description: '필요한 재료'),
                const SizedBox(height: 12),
                _ListSurface(
                  children: recipe.ingredients
                      .map((item) => _CheckRow(text: item))
                      .toList(),
                ),
                const SizedBox(height: 28),
                const SectionHeading(
                    title: 'Steps', description: '천천히 따라 만드는 과정'),
                const SizedBox(height: 12),
                _ListSurface(
                  children: recipe.steps.indexed
                      .map((item) =>
                          _StepRow(number: item.$1 + 1, text: item.$2))
                      .toList(),
                ),
                const SizedBox(height: 28),
                const SectionHeading(title: 'Tools', description: '필요한 조리 도구'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: recipe.requiredTools
                      .map((tool) =>
                          _MetaChip(icon: Icons.kitchen_outlined, label: tool))
                      .toList(),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          color: AppColors.surface,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Row(
            children: [
              OutlinedButton.icon(
                onPressed: () => state.toggleWantToMake(recipe.id),
                icon: Icon(saved
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded),
                label: const Text('Want to Make'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => MadeItScreen(recipe: recipe)),
                  ),
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Made It'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 34),
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.secondarySurface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.secondaryText),
          const SizedBox(width: 6),
          Text(label,
              style: AppTheme.english(size: 12, weight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _ListSurface extends StatelessWidget {
  const _ListSurface({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(children: children),
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(children: [
        const Icon(Icons.circle_outlined,
            size: 18, color: AppColors.secondaryText),
        const SizedBox(width: 10),
        Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
      ]),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.number, required this.text});
  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CircleAvatar(
          radius: 15,
          backgroundColor: const Color(0xFFF1D8D3),
          child: Text('$number',
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary)),
        ),
        const SizedBox(width: 12),
        Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
      ]),
    );
  }
}
