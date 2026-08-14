import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/asset_or_file_image.dart';
import '../../state/app_scope.dart';
import '../recipe/recipe_detail_screen.dart';

class MadeRecordsScreen extends StatelessWidget {
  const MadeRecordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final records = state.madeRecords;
    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Made Records',
              style: AppTheme.english(size: 20, weight: FontWeight.w700)),
          Text('직접 만들며 달라진 취향의 기록',
              style: Theme.of(context).textTheme.bodySmall),
        ]),
      ),
      body: records.isEmpty
          ? const _EmptyMadeRecords()
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              itemCount: records.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final record = records[index];
                final result = state
                    .recommendations()
                    .where((item) => item.recipe.id == record.recipeId)
                    .firstOrNull;
                if (result == null) return const SizedBox.shrink();
                final recipe = result.recipe;
                final image = record.imagePath.isEmpty
                    ? recipe.imagePath
                    : record.imagePath;
                return Material(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => RecipeDetailScreen(result: result),
                    )),
                    child: Row(children: [
                      SizedBox(
                        width: 108,
                        height: 108,
                        child: AssetOrFileImage(path: image),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(recipe.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTheme.english(
                                      size: 14, weight: FontWeight.w700)),
                              const SizedBox(height: 7),
                              Row(children: [
                                const Icon(Icons.star_rounded,
                                    size: 18, color: Color(0xFFE3B35A)),
                                const SizedBox(width: 4),
                                Text(record.rating.toStringAsFixed(0)),
                                const SizedBox(width: 10),
                                Text(_date(record.madeAt),
                                    style:
                                        Theme.of(context).textTheme.bodySmall),
                              ]),
                              if (record.memo.isNotEmpty) ...[
                                const SizedBox(height: 7),
                                Text(record.memo,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        Theme.of(context).textTheme.bodySmall),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ]),
                  ),
                );
              },
            ),
    );
  }

  static String _date(DateTime value) =>
      '${value.year}.${value.month.toString().padLeft(2, '0')}.${value.day.toString().padLeft(2, '0')}';
}

class _EmptyMadeRecords extends StatelessWidget {
  const _EmptyMadeRecords();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.restaurant_menu_rounded,
              size: 44, color: AppColors.primary),
          const SizedBox(height: 14),
          Text('아직 Made 기록이 없어요',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text('레시피를 만들어본 뒤 나만의 변화와 만족도를 남겨보세요.',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppColors.secondaryText)),
        ]),
      ),
    );
  }
}
