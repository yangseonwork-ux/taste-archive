import 'package:flutter/material.dart';

import '../../domain/models/taste_entry.dart';
import '../../domain/models/taste_tag.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'asset_or_file_image.dart';
import 'taste_tag_chip.dart';

class TasteCard extends StatelessWidget {
  const TasteCard({
    super.key,
    required this.entry,
    required this.onTap,
    required this.onLoved,
    this.compact = false,
  });

  final TasteEntry entry;
  final VoidCallback onTap;
  final VoidCallback onLoved;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${entry.name}, ${entry.memo}',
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
                    aspectRatio: compact ? 1.45 : 1.55,
                    child: AssetOrFileImage(path: entry.imagePath),
                  ),
                  Positioned(
                    right: 12,
                    top: 12,
                    child: Material(
                      color: Colors.white.withOpacity(.94),
                      shape: const CircleBorder(),
                      child: IconButton(
                        onPressed: onLoved,
                        tooltip: entry.loved ? 'Loved 해제' : 'Loved 표시',
                        icon: Icon(
                          entry.loved
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color:
                              entry.loved ? AppColors.primary : AppColors.text,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 15, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.english(
                          size: compact ? 16 : 18, weight: FontWeight.w700),
                    ),
                    if (entry.memo.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Text(
                        entry.memo,
                        maxLines: compact ? 1 : 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.secondaryText,
                            ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 7,
                      runSpacing: 7,
                      children: [
                        ...entry.flavorTagIds.take(compact ? 2 : 3).map(
                              (id) => TasteTagChip(tag: TasteTags.byId(id)),
                            ),
                        if (!compact && entry.textureTagIds.isNotEmpty)
                          TasteTagChip(
                            tag: TasteTags.byId(entry.textureTagIds.first),
                            variant: TasteTagVariant.texture,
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
