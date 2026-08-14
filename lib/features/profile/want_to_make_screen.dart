import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/recipe_card.dart';
import '../../state/app_scope.dart';
import '../recipe/recipe_detail_screen.dart';

class WantToMakeScreen extends StatefulWidget {
  const WantToMakeScreen({super.key});

  @override
  State<WantToMakeScreen> createState() => _WantToMakeScreenState();
}

class _WantToMakeScreenState extends State<WantToMakeScreen> {
  int _minutes = 30;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final results = state
        .recommendations(availableTimeMinutes: _minutes, makeNow: true)
        .where((result) => state.wantsToMake(result.recipe.id))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Want to Make',
              style: AppTheme.english(size: 20, weight: FontWeight.w700)),
          Text('지금 가능한 시간에 맞춰 골라보세요',
              style: Theme.of(context).textTheme.bodySmall),
        ]),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [15, 30, 60].map((value) {
                final selected = _minutes == value;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                      value == 60 ? 'Take my time' : '$value min',
                      style:
                          AppTheme.english(size: 12, weight: FontWeight.w700),
                    ),
                    selected: selected,
                    selectedColor: const Color(0xFFF1D8D3),
                    side: BorderSide(
                        color: selected ? AppColors.primary : AppColors.border),
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _minutes = value),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),
          if (results.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 48),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: const Column(children: [
                Icon(Icons.bookmark_add_outlined,
                    size: 40, color: AppColors.secondaryText),
                SizedBox(height: 12),
                Text('아직 만들고 싶은 음식이 없어요'),
              ]),
            )
          else
            ...results.map((result) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: RecipeCard(
                    width: double.infinity,
                    recipe: result.recipe,
                    reason: result.reasons.first,
                    saved: true,
                    onSave: () => state.toggleWantToMake(result.recipe.id),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => RecipeDetailScreen(result: result)),
                    ),
                  ),
                )),
        ],
      ),
    );
  }
}
