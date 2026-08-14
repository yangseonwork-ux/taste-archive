import 'package:flutter/material.dart';

import '../../domain/models/recipe.dart';
import '../../domain/models/taste_tag.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'asset_or_file_image.dart';
import 'taste_tag_chip.dart';

class RecipeCard extends StatelessWidget {
  const RecipeCard({
    super.key,
    required this.recipe,
    required this.reason,
    required this.saved,
    required this.onTap,
    required this.onSave,
    this.width = 294,
  });

  final Recipe recipe;
  final String reason;
  final bool saved;
  final VoidCallback onTap;
  final VoidCallback onSave;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 1.45,
                    child: AssetOrFileImage(path: recipe.imagePath),
                  ),
                  Positioned(
                    right: 12,
                    top: 12,
                    child: Material(
                      color: Colors.white.withOpacity(.94),
                      shape: const CircleBorder(),
                      child: IconButton(
                        onPressed: onSave,
                        tooltip:
                            saved ? 'Want to Make에서 제거' : 'Want to Make에 저장',
                        icon: Icon(
                          saved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          color: saved ? AppColors.primary : AppColors.text,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipe.name,
                      style:
                          AppTheme.english(size: 17, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      recipe.koreanDescription,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.secondaryText,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      reason,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.primaryPressed,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 7,
                      runSpacing: 7,
                      children: [
                        ...recipe.flavorTagIds.take(2).map(
                              (id) => TasteTagChip(tag: TasteTags.byId(id)),
                            ),
                        _InfoPill(
                          icon: Icons.schedule_rounded,
                          label: '${recipe.cookingTimeMinutes} min',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 32),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.secondarySurface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.secondaryText),
          const SizedBox(width: 5),
          Text(label,
              style: AppTheme.english(size: 12, weight: FontWeight.w500)),
        ],
      ),
    );
  }
}
