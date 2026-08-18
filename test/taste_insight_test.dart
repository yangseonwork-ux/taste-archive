import 'package:flutter_test/flutter_test.dart';
import 'package:taste_archive/domain/models/taste_entry.dart';
import 'package:taste_archive/domain/models/taste_profile.dart';
import 'package:taste_archive/domain/models/user_data.dart';
import 'package:taste_archive/domain/services/taste_insight_calculator.dart';

TasteEntry _taste({
  required String id,
  required List<String> flavors,
  String? madeRecordId,
}) {
  final createdAt = DateTime(2026, 8, 18);
  return TasteEntry(
    id: id,
    name: id,
    imagePath: '',
    category: TasteCategory.food,
    flavorTagIds: flavors,
    textureTagIds: const [],
    source: '',
    memo: '',
    loved: false,
    rating: null,
    experienceDate: TasteExperienceDate.fromLocalDateTime(createdAt),
    createdAt: createdAt,
    madeRecordId: madeRecordId,
  );
}

void main() {
  const calculator = TasteInsightCalculator();

  test('reports the exact number of experiences supporting a combination', () {
    const profile = TasteProfile(
      flavorScores: {'fresh': 3, 'creamy': 3},
      textureScores: {},
      favoriteCombinations: ['creamy+fresh'],
    );

    final insight = calculator.calculate(
      tastes: [
        _taste(id: 'one', flavors: ['fresh', 'creamy']),
        _taste(id: 'two', flavors: ['creamy', 'fresh']),
        _taste(id: 'three', flavors: ['fresh']),
      ],
      madeRecords: const [],
      profile: profile,
    );

    expect(insight.tagIds, ['creamy', 'fresh']);
    expect(insight.evidenceCount, 2);
  });

  test('does not double count the collection projection of a Made record', () {
    final date = DateTime(2026, 8, 18);
    final made = MadeRecord(
      id: 'made-1',
      recipeId: 'recipe-1',
      madeAt: date,
      imagePath: '',
      rating: 5,
      memo: '',
      wouldMakeAgain: true,
      flavorTagIds: const ['fresh'],
      textureTagIds: const [],
    );
    const profile = TasteProfile(
      flavorScores: {'fresh': 3},
      textureScores: {},
      favoriteCombinations: [],
    );

    final insight = calculator.calculate(
      tastes: [
        _taste(id: 'projection', flavors: ['fresh'], madeRecordId: made.id),
      ],
      madeRecords: [made],
      profile: profile,
    );

    expect(insight.evidenceCount, 1);
  });
}
