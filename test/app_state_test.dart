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
    final before = List<TasteEntry>.of(state.tastes);

    final saved = await state.toggleLoved(state.tastes.first);

    expect(saved, isFalse);
    expect(state.tastes.first.loved, before.first.loved);
    expect(state.persistenceMessage, '테스트 저장 실패');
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
