import '../models/recipe.dart';
import '../models/taste_profile.dart';
import '../models/user_data.dart';

class RecommendationContext {
  const RecommendationContext({
    required this.profile,
    required this.preferences,
    required this.availableTimeMinutes,
    required this.makeNow,
  });

  final TasteProfile profile;
  final UserPreferences preferences;
  final int availableTimeMinutes;
  final bool makeNow;
}

abstract interface class RecommendationEngine {
  List<RecommendationResult> recommend(
    List<Recipe> recipes,
    RecommendationContext context,
  );
}

class RuleBasedRecommendationEngine implements RecommendationEngine {
  const RuleBasedRecommendationEngine();

  @override
  List<RecommendationResult> recommend(
    List<Recipe> recipes,
    RecommendationContext context,
  ) {
    final results = recipes.map((recipe) {
      final tasteMatch = _tasteMatch(recipe, context.profile);
      final cookingFit = _cookingFit(recipe, context.preferences);
      final timeFit = recipe.cookingTimeMinutes <= context.availableTimeMinutes
          ? 1.0
          : (context.availableTimeMinutes / recipe.cookingTimeMinutes)
              .clamp(0.0, 1.0);
      final novelty = _novelty(recipe, context.profile);

      final score = context.makeNow
          ? tasteMatch * 0.5 + cookingFit * 0.3 + timeFit * 0.2
          : tasteMatch * 0.75 + cookingFit * 0.15 + novelty * 0.1;

      final reasons = <String>[];
      final matched = recipe.flavorTagIds
          .where(context.profile.favoriteFlavorIds.contains)
          .take(2)
          .toList();
      if (matched.isNotEmpty) {
        reasons.add('${matched.map(_titleCase).join(' + ')} 취향과 잘 맞아요');
      }
      if (recipe.cookingTimeMinutes <= context.availableTimeMinutes) {
        reasons.add('${recipe.cookingTimeMinutes}분 안에 만들 수 있어요');
      }
      if (_difficultyFits(recipe, context.preferences.cookingLevel)) {
        reasons.add('현재 요리 수준에 편안해요');
      }
      if (reasons.isEmpty) reasons.add('새로운 맛의 조합을 탐색해보세요');

      return RecommendationResult(
          recipe: recipe, score: score, reasons: reasons);
    }).toList()
      ..sort((a, b) => b.score.compareTo(a.score));

    return results;
  }

  double _tasteMatch(Recipe recipe, TasteProfile profile) {
    if (profile.flavorScores.isEmpty) return 0.5;
    final maxFlavor =
        profile.flavorScores.values.reduce((a, b) => a > b ? a : b);
    final flavor = recipe.flavorTagIds.fold<double>(
          0,
          (sum, id) => sum + (profile.flavorScores[id] ?? 0) / maxFlavor,
        ) /
        recipe.flavorTagIds.length;
    final maxTexture = profile.textureScores.isEmpty
        ? 1.0
        : profile.textureScores.values.reduce((a, b) => a > b ? a : b);
    final texture = recipe.textureTagIds.isEmpty
        ? 0.5
        : recipe.textureTagIds.fold<double>(
              0,
              (sum, id) => sum + (profile.textureScores[id] ?? 0) / maxTexture,
            ) /
            recipe.textureTagIds.length;
    return (flavor * 0.7 + texture * 0.3).clamp(0.0, 1.0);
  }

  double _cookingFit(Recipe recipe, UserPreferences preferences) {
    if (preferences.cookingLevel == CookingLevel.rarely) return 0.4;
    final difficulty =
        _difficultyFits(recipe, preferences.cookingLevel) ? 1.0 : 0.35;
    final ingredients =
        (1 - (recipe.ingredientCount - 4).clamp(0, 8) / 10).clamp(0.2, 1.0);
    final tools =
        (1 - (recipe.requiredTools.length - 1).clamp(0, 4) / 6).clamp(0.3, 1.0);
    final time =
        recipe.cookingTimeMinutes <= preferences.preferredMaxCookingMinutes
            ? 1.0
            : 0.45;
    return difficulty * 0.35 + ingredients * 0.2 + tools * 0.25 + time * 0.2;
  }

  bool _difficultyFits(Recipe recipe, CookingLevel level) {
    final levelIndex = switch (level) {
      CookingLevel.rarely => 0,
      CookingLevel.starting => 0,
      CookingLevel.comfortable => 1,
      CookingLevel.confident => 2,
    };
    return recipe.difficulty.index <= levelIndex;
  }

  double _novelty(Recipe recipe, TasteProfile profile) {
    final known =
        recipe.flavorTagIds.where(profile.flavorScores.containsKey).length;
    if (known == 0) return 0.35;
    if (known == recipe.flavorTagIds.length) return 0.45;
    return 1.0;
  }

  String _titleCase(String value) {
    return '${value[0].toUpperCase()}${value.substring(1)}';
  }
}
