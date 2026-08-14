import 'recipe.dart';

class TasteProfile {
  const TasteProfile({
    required this.flavorScores,
    required this.textureScores,
    required this.favoriteCombinations,
  });

  final Map<String, double> flavorScores;
  final Map<String, double> textureScores;
  final List<String> favoriteCombinations;

  List<String> get favoriteFlavorIds => _topKeys(flavorScores, 4);
  List<String> get favoriteTextureIds => _topKeys(textureScores, 3);

  static List<String> _topKeys(Map<String, double> scores, int count) {
    final entries = scores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries.take(count).map((entry) => entry.key).toList();
  }
}

class RecommendationResult {
  const RecommendationResult({
    required this.recipe,
    required this.score,
    required this.reasons,
  });

  final Recipe recipe;
  final double score;
  final List<String> reasons;
}
