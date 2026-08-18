import 'package:flutter_test/flutter_test.dart';
import 'package:taste_archive/data/repositories/mock_recipe_repository.dart';
import 'package:taste_archive/domain/models/taste_entry.dart';
import 'package:taste_archive/domain/repositories/taste_repository.dart';
import 'package:taste_archive/state/app_state.dart';

class _FailingTasteRepository implements TasteRepository {
  @override
  Future<TasteDataLoadResult> load() async =>
      const TasteDataLoadResult.missing();

  @override
  Future<void> save(StoredUserData data) {
    throw const TastePersistenceException('테스트 저장 실패');
  }
}

void main() {
  test('rolls back in-memory changes when persistence fails', () async {
    final state = AppState(
      repository: _FailingTasteRepository(),
      recipeRepository: const MockRecipeRepository(),
    );
    await state.initialize();
    final now = DateTime(2026, 8, 18);
    final saved = await state.addTaste(TasteEntry(
      id: 'taste-1',
      name: 'Test taste',
      imagePath: 'assets/images/lemon_ricotta_toast.png',
      category: TasteCategory.food,
      flavorTagIds: const ['fresh'],
      textureTagIds: const ['crispy'],
      source: '',
      memo: '',
      loved: false,
      rating: null,
      experienceDate: TasteExperienceDate.fromLocalDateTime(now),
      createdAt: now,
    ));

    expect(saved, isFalse);
    expect(state.tastes, isEmpty);
    expect(state.persistenceMessage, '테스트 저장 실패');
  });

  test('does not use sample tastes as a new user archive', () async {
    final state = AppState(
      repository: _FailingTasteRepository(),
      recipeRepository: const MockRecipeRepository(),
    );

    await state.initialize();

    expect(state.tastes, isEmpty);
    expect(state.tasteInsight.hasEvidence, isFalse);
  });

  test('loads recipes through RecipeRepository during initialization',
      () async {
    final state = AppState(
      repository: _FailingTasteRepository(),
      recipeRepository: const MockRecipeRepository(),
    );

    await state.initialize();

    expect(state.recipes, isNotEmpty);
    expect(state.recommendations(), isNotEmpty);
  });
}
