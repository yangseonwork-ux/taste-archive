import 'package:flutter_test/flutter_test.dart';
import 'package:taste_archive/data/mock/mock_data.dart';
import 'package:taste_archive/domain/models/taste_entry.dart';
import 'package:taste_archive/domain/models/user_data.dart';
import 'package:taste_archive/domain/services/recommendation_engine.dart';
import 'package:taste_archive/domain/services/taste_profile_calculator.dart';

void main() {
  const preferences = UserPreferences(
    cookingLevel: CookingLevel.starting,
    preferredMaxCookingMinutes: 30,
    startingFlavorTagIds: [],
  );

  test('loved taste contributes more strongly to the taste profile', () {
    const calculator = TasteProfileCalculator();
    final profile = calculator.calculate(
      tastes: MockData.tastes,
      madeRecords: const [],
      preferences: preferences,
      wantToMake: const [],
      recipeFlavorTags: const {},
    );

    expect(profile.flavorScores['fresh'],
        greaterThan(profile.flavorScores['roasted']!));
    expect(profile.favoriteFlavorIds, contains('fresh'));
  });

  test('make now ranking rewards recipes inside available time', () {
    const calculator = TasteProfileCalculator();
    final profile = calculator.calculate(
      tastes: MockData.tastes,
      madeRecords: const [],
      preferences: preferences,
      wantToMake: const [],
      recipeFlavorTags: const {},
    );
    const engine = RuleBasedRecommendationEngine();
    final results = engine.recommend(
      MockData.recipes,
      RecommendationContext(
        profile: profile,
        preferences: preferences,
        availableTimeMinutes: 15,
        makeNow: true,
      ),
    );

    expect(results.first.recipe.cookingTimeMinutes, lessThanOrEqualTo(15));
  });

  test('a Made collection projection is not counted twice', () {
    final madeAt = DateTime(2026, 8, 14);
    final record = MadeRecord(
      id: 'made-1',
      recipeId: 'recipe-1',
      madeAt: madeAt,
      imagePath: '',
      rating: 5,
      memo: '좋았어요',
      wouldMakeAgain: true,
      flavorTagIds: const ['fresh', 'creamy'],
      textureTagIds: const ['soft'],
    );
    final projection = TasteEntry(
      id: 'taste-1',
      name: 'Made recipe',
      imagePath: 'assets/images/lemon_ricotta_toast.png',
      category: TasteCategory.madeByMe,
      flavorTagIds: record.flavorTagIds,
      textureTagIds: record.textureTagIds,
      source: 'Made by Me',
      memo: record.memo,
      loved: record.wouldMakeAgain,
      rating: record.rating,
      experienceDate: TasteExperienceDate.fromLocalDateTime(madeAt),
      createdAt: madeAt,
      recipeId: record.recipeId,
      madeRecordId: record.id,
    );
    const calculator = TasteProfileCalculator();

    final withProjection = calculator.calculate(
      tastes: [projection],
      madeRecords: [record],
      preferences: preferences,
      wantToMake: const [],
      recipeFlavorTags: const {},
    );
    final recordOnly = calculator.calculate(
      tastes: const [],
      madeRecords: [record],
      preferences: preferences,
      wantToMake: const [],
      recipeFlavorTags: const {},
    );

    expect(withProjection.flavorScores, recordOnly.flavorScores);
    expect(withProjection.textureScores, recordOnly.textureScores);
    expect(withProjection.favoriteCombinations, ['creamy+fresh']);
  });
}
