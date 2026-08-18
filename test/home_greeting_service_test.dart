import 'package:flutter_test/flutter_test.dart';
import 'package:taste_archive/domain/models/taste_entry.dart';
import 'package:taste_archive/domain/models/taste_profile.dart';
import 'package:taste_archive/domain/models/user_data.dart';
import 'package:taste_archive/domain/services/home_greeting_service.dart';

const _preferences = UserPreferences(
  cookingLevel: CookingLevel.starting,
  preferredMaxCookingMinutes: 30,
  startingFlavorTagIds: [],
);

TasteEntry _neutralTaste(String id) {
  final createdAt = DateTime(2026, 8, 17, 16);
  return TasteEntry(
    id: id,
    name: id,
    imagePath: '',
    category: TasteCategory.food,
    flavorTagIds: const [],
    textureTagIds: const ['neutral-test-texture'],
    source: '',
    memo: '',
    loved: false,
    rating: null,
    experienceDate: TasteExperienceDate.fromLocalDateTime(createdAt),
    createdAt: createdAt,
  );
}

HomeGreetingContext _context(DateTime now) => HomeGreetingContext(
      now: now,
      tastes: [for (var index = 0; index < 6; index++) _neutralTaste('$index')],
      madeRecords: const [],
      wantToMake: const [],
      recipes: const [],
      preferences: _preferences,
      profile: const TasteProfile(
        flavorScores: {},
        textureScores: {},
        favoriteCombinations: [],
      ),
      recentMessageIds: const [],
    );

void main() {
  const service = HomeGreetingService();

  test('uses the approved half-hour boundaries in local time', () {
    expect(service.select(_context(DateTime(2026, 8, 18, 11, 29))).id, '1');
    expect(service.select(_context(DateTime(2026, 8, 18, 11, 30))).id, '11');
    expect(service.select(_context(DateTime(2026, 8, 18, 14, 30))).id, '21');
    expect(service.select(_context(DateTime(2026, 8, 18, 17, 30))).id, '31');
    expect(service.select(_context(DateTime(2026, 8, 18, 21, 30))).id, '41');
  });

  test('empty archives get a cautious start message instead of an analysis',
      () {
    final greeting = service.select(HomeGreetingContext(
      now: DateTime(2026, 8, 18, 9),
      tastes: const [],
      madeRecords: const [],
      wantToMake: const [],
      recipes: const [],
      preferences: _preferences,
      profile: const TasteProfile(
        flavorScores: {},
        textureScores: {},
        favoriteCombinations: [],
      ),
      recentMessageIds: const [],
    ));

    expect(greeting.id, '46');
    expect(greeting.reason, '기록 없음');
  });
}
