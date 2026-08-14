import 'package:flutter_test/flutter_test.dart';
import 'package:taste_archive/data/mock/mock_data.dart';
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
}
