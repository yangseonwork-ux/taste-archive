import 'package:flutter/material.dart';

import '../../domain/models/taste_tag.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

enum TasteTagVariant { compact, selectable, analytical, texture }

class TasteTagChip extends StatelessWidget {
  const TasteTagChip({
    super.key,
    required this.tag,
    this.variant = TasteTagVariant.compact,
    this.selected = false,
    this.onTap,
  });

  final TasteTag tag;
  final TasteTagVariant variant;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final texture =
        variant == TasteTagVariant.texture || tag.type == TasteTagType.texture;
    final compact = variant == TasteTagVariant.compact;
    final group = _groupColors(tag.group, tag.id);
    final filled =
        !texture && (variant == TasteTagVariant.analytical || selected);
    final interactive = onTap != null;
    final background = texture
        ? (selected ? const Color(0xFFE7E7E3) : AppColors.surface)
        : (filled ? group.background : AppColors.secondarySurface);
    final border = texture
        ? (selected ? const Color(0xFFB8B7B2) : AppColors.border)
        : (!filled && !compact
            ? AppColors.neutralTagBorder
            : Colors.transparent);

    final content = AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      constraints: BoxConstraints(minHeight: interactive ? 44 : 32),
      padding: EdgeInsets.symmetric(
        horizontal: interactive ? 14 : 11,
        vertical: interactive ? 10 : 7,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (compact && !texture) ...[
            Container(
              width: 8,
              height: 8,
              decoration:
                  BoxDecoration(color: group.indicator, shape: BoxShape.circle),
            ),
            const SizedBox(width: 7),
          ],
          if (texture) ...[
            Icon(_textureIcon(tag.id),
                size: 15, color: AppColors.neutralTagText),
            const SizedBox(width: 6),
          ],
          Text(
            tag.label,
            textAlign: TextAlign.center,
            style: AppTheme.english(
              size: interactive ? 14 : 12,
              weight: interactive ? FontWeight.w700 : FontWeight.w500,
              color: texture
                  ? AppColors.text
                  : (filled ? group.text : AppColors.neutralTagText),
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return content;
    return Semantics(
      button: true,
      selected: selected,
      label: '${tag.koreanLabel} 맛 태그',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: content,
      ),
    );
  }

  _TagColors _groupColors(TasteTagGroup group, String tagId) {
    return switch (group) {
      TasteTagGroup.coolBright => _TagColors(
          background: tagId == 'tangy'
              ? const Color(0xFFC8DBD9)
              : const Color(0xFFDCE8E7),
          text: const Color(0xFF355D59),
          indicator: AppColors.mist,
        ),
      TasteTagGroup.softRounded => _TagColors(
          background: switch (tagId) {
            'nutty' => const Color(0xFFDEC89A),
            'sweet' => const Color(0xFFEDDCB5),
            _ => const Color(0xFFF4EACC),
          },
          text: const Color(0xFF66501F),
          indicator: AppColors.butter,
        ),
      TasteTagGroup.deepWarm => _TagColors(
          background: switch (tagId) {
            'spicy' => const Color(0xFFE9BDB3),
            'roasted' => const Color(0xFFD3BEB5),
            _ => const Color(0xFFE9D8D1),
          },
          text: const Color(0xFF6B4037),
          indicator: AppColors.earth,
        ),
      TasteTagGroup.texture => const _TagColors(
          background: AppColors.secondarySurface,
          text: AppColors.neutralTagText,
          indicator: AppColors.secondaryText,
        ),
    };
  }

  IconData _textureIcon(String id) {
    return switch (id) {
      'crispy' => Icons.auto_awesome_outlined,
      'chewy' => Icons.waves_rounded,
      'crunchy' => Icons.grain_rounded,
      'silky' => Icons.water_drop_outlined,
      _ => Icons.blur_on_rounded,
    };
  }
}

class _TagColors {
  const _TagColors({
    required this.background,
    required this.text,
    required this.indicator,
  });
  final Color background;
  final Color text;
  final Color indicator;
}
