import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/asset_or_file_image.dart';
import '../../core/widgets/section_heading.dart';
import '../../core/widgets/taste_tag_chip.dart';
import '../../domain/models/taste_entry.dart';
import '../../domain/models/taste_tag.dart';
import '../../state/app_scope.dart';
import '../add_taste/add_taste_screen.dart';

class TasteDetailScreen extends StatelessWidget {
  const TasteDetailScreen({super.key, required this.entry});
  final TasteEntry entry;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final current = state.tastes
        .firstWhere((item) => item.id == entry.id, orElse: () => entry);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 360,
            pinned: true,
            actions: [
              IconButton(
                onPressed: () => state.toggleLoved(current),
                tooltip: 'Loved',
                icon: Icon(
                    current.loved
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: current.loved ? AppColors.primary : AppColors.text),
              ),
              PopupMenuButton<String>(
                onSelected: (value) async {
                  if (value == 'edit') {
                    await Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => AddTasteScreen(initialEntry: current),
                    ));
                  }
                  if (value == 'delete') {
                    final deleted = await state.deleteTaste(current.id);
                    if (!context.mounted) return;
                    if (deleted) {
                      Navigator.of(context).pop();
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            state.persistenceMessage ?? '기록을 삭제하지 못했어요.',
                          ),
                        ),
                      );
                    }
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('기록 수정')),
                  PopupMenuItem(value: 'delete', child: Text('기록 삭제'))
                ],
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: AssetOrFileImage(path: current.imagePath),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 36),
            sliver: SliverList.list(
              children: [
                Text(current.name,
                    style: AppTheme.english(size: 27, weight: FontWeight.w700)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(current.category.koreanLabel,
                        style: Theme.of(context).textTheme.bodySmall),
                    if (current.source.isNotEmpty) ...[
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Text('·', style: TextStyle(fontSize: 14)),
                      ),
                      Expanded(
                        child: Text(current.source,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: AppColors.secondaryText)),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 24),
                const SectionHeading(
                    title: 'Why I Loved It', description: '그 맛에서 특히 좋았던 점'),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    current.memo.isEmpty ? '아직 메모가 없어요.' : current.memo,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                const SizedBox(height: 26),
                const SectionHeading(
                    title: 'Flavor', description: '이 경험에서 기록한 맛'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: current.flavorTagIds
                      .map((id) => TasteTagChip(tag: TasteTags.byId(id)))
                      .toList(),
                ),
                if (current.textureTagIds.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  const SectionHeading(
                      title: 'Texture', description: '기억에 남은 식감'),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: current.textureTagIds
                        .map((id) => TasteTagChip(
                            tag: TasteTags.byId(id),
                            variant: TasteTagVariant.texture))
                        .toList(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
