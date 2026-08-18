import '../models/taste_entry.dart';
import '../models/taste_insight.dart';
import '../models/taste_profile.dart';
import '../models/user_data.dart';

class TasteInsightCalculator {
  const TasteInsightCalculator();

  TasteInsight calculate({
    required List<TasteEntry> tastes,
    required List<MadeRecord> madeRecords,
    required TasteProfile profile,
  }) {
    final flavorCounts = <String, int>{};
    final combinationCounts = <String, int>{};

    void addExperience(Iterable<String> rawTagIds) {
      final tagIds = rawTagIds.toSet().toList()..sort();
      for (final id in tagIds) {
        flavorCounts.update(id, (value) => value + 1, ifAbsent: () => 1);
      }
      for (var i = 0; i < tagIds.length; i++) {
        for (var j = i + 1; j < tagIds.length; j++) {
          final key = '${tagIds[i]}+${tagIds[j]}';
          combinationCounts.update(
            key,
            (value) => value + 1,
            ifAbsent: () => 1,
          );
        }
      }
    }

    for (final taste in tastes) {
      if (taste.madeRecordId == null) addExperience(taste.flavorTagIds);
    }
    for (final record in madeRecords) {
      addExperience(record.flavorTagIds);
    }

    for (final combination in profile.favoriteCombinations) {
      final count = combinationCounts[combination] ?? 0;
      if (count >= 2) {
        return TasteInsight(
          tagIds: combination.split('+'),
          evidenceCount: count,
        );
      }
    }

    for (final flavorId in profile.favoriteFlavorIds) {
      final count = flavorCounts[flavorId] ?? 0;
      if (count > 0) {
        return TasteInsight(tagIds: [flavorId], evidenceCount: count);
      }
    }

    return const TasteInsight.empty();
  }
}
