import '../models/taste_entry.dart';
import '../models/taste_profile.dart';
import '../models/user_data.dart';

class TasteProfileCalculator {
  const TasteProfileCalculator();

  TasteProfile calculate({
    required List<TasteEntry> tastes,
    required List<MadeRecord> madeRecords,
    required UserPreferences preferences,
    required List<WantToMakeEntry> wantToMake,
    required Map<String, List<String>> recipeFlavorTags,
  }) {
    final flavorScores = <String, double>{};
    final textureScores = <String, double>{};
    final combinationScores = <String, double>{};

    void add(Map<String, double> scores, String id, double amount) {
      scores.update(id, (value) => value + amount, ifAbsent: () => amount);
    }

    for (final tagId in preferences.startingFlavorTagIds) {
      add(flavorScores, tagId, 0.5);
    }

    for (final taste in tastes) {
      final ratingBoost = taste.rating == null
          ? 0.0
          : ((taste.rating! - 3).clamp(0, 2) / 2) * 0.6;
      final weight = 1.0 + (taste.loved ? 1.0 : 0.0) + ratingBoost;
      for (final tagId in taste.flavorTagIds) {
        add(flavorScores, tagId, weight);
      }
      for (final tagId in taste.textureTagIds) {
        add(textureScores, tagId, weight);
      }
      final sorted = [...taste.flavorTagIds]..sort();
      for (var i = 0; i < sorted.length; i++) {
        for (var j = i + 1; j < sorted.length; j++) {
          add(combinationScores, '${sorted[i]}+${sorted[j]}', weight);
        }
      }
    }

    for (final saved in wantToMake) {
      for (final tagId in recipeFlavorTags[saved.recipeId] ?? const []) {
        add(flavorScores, tagId, 0.4);
      }
    }

    for (final record in madeRecords) {
      final weight = 1.2 + (record.wouldMakeAgain ? 1.0 : 0.0);
      for (final tagId in record.flavorTagIds) {
        add(flavorScores, tagId, weight);
      }
      for (final tagId in record.textureTagIds) {
        add(textureScores, tagId, weight);
      }
    }

    final combinations = combinationScores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return TasteProfile(
      flavorScores: flavorScores,
      textureScores: textureScores,
      favoriteCombinations:
          combinations.take(3).map((entry) => entry.key).toList(),
    );
  }
}
