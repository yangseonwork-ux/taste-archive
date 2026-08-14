import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/taste_card.dart';
import '../../domain/models/taste_entry.dart';
import '../../state/app_scope.dart';
import '../taste_detail/taste_detail_screen.dart';

enum CollectionFilter { all, loved, madeByMe }

class CollectionScreen extends StatefulWidget {
  const CollectionScreen({super.key});

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  CollectionFilter _filter = CollectionFilter.all;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final entries = state.tastes.where((entry) {
      final matchesFilter = switch (_filter) {
        CollectionFilter.all => true,
        CollectionFilter.loved => entry.loved,
        CollectionFilter.madeByMe => entry.category == TasteCategory.madeByMe,
      };
      final query = _query.trim().toLowerCase();
      final matchesQuery = query.isEmpty ||
          entry.name.toLowerCase().contains(query) ||
          entry.memo.toLowerCase().contains(query) ||
          entry.flavorTagIds.any((tag) => tag.contains(query));
      return matchesFilter && matchesQuery;
    }).toList();

    return CustomScrollView(
      slivers: [
        SliverSafeArea(
          bottom: false,
          sliver: SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 112),
            sliver: SliverList.list(
              children: [
                TextField(
                  onChanged: (value) => setState(() => _query = value),
                  decoration: const InputDecoration(
                    hintText: '지난 맛을 검색해보세요',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterChip(
                          label: 'All Tastes',
                          selected: _filter == CollectionFilter.all,
                          onTap: () => _setFilter(CollectionFilter.all)),
                      const SizedBox(width: 8),
                      _FilterChip(
                          label: 'Loved',
                          selected: _filter == CollectionFilter.loved,
                          onTap: () => _setFilter(CollectionFilter.loved)),
                      const SizedBox(width: 8),
                      _FilterChip(
                          label: 'Made by Me',
                          selected: _filter == CollectionFilter.madeByMe,
                          onTap: () => _setFilter(CollectionFilter.madeByMe)),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                if (entries.isEmpty)
                  const _EmptyCollection()
                else
                  ...entries.map(
                    (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: TasteCard(
                        entry: entry,
                        onLoved: () => state.toggleLoved(entry),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => TasteDetailScreen(entry: entry)),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _setFilter(CollectionFilter value) => setState(() => _filter = value);
}

class _FilterChip extends StatelessWidget {
  const _FilterChip(
      {required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label,
          style: AppTheme.english(size: 12, weight: FontWeight.w700)),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: const Color(0xFFF1D8D3),
      backgroundColor: AppColors.surface,
      side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 7),
    );
  }
}

class _EmptyCollection extends StatelessWidget {
  const _EmptyCollection();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 54),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(Icons.photo_library_outlined,
              size: 42, color: AppColors.secondaryText),
          const SizedBox(height: 14),
          Text('아직 해당하는 맛이 없어요',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text('새로운 맛의 순간을 기록해보세요.',
              style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
