import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taste_archive/data/mock/mock_data.dart';
import 'package:taste_archive/data/repositories/local_taste_repository.dart';
import 'package:taste_archive/domain/models/user_data.dart';
import 'package:taste_archive/domain/repositories/taste_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const preferences = UserPreferences(
    cookingLevel: CookingLevel.starting,
    preferredMaxCookingMinutes: 30,
    startingFlavorTagIds: ['fresh'],
  );

  StoredUserData sampleData({bool onboardingComplete = true}) {
    return StoredUserData(
      tastes: MockData.tastes,
      wantToMake: const [],
      madeRecords: const [],
      preferences: preferences,
      onboardingComplete: onboardingComplete,
    );
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('returns missing when no local data exists', () async {
    final result = await LocalTasteRepository().load();

    expect(result.status, TasteDataLoadStatus.missing);
    expect(result.data, isNull);
  });

  test('round trips versioned user data', () async {
    final repository = LocalTasteRepository();
    await repository.save(sampleData());

    final result = await repository.load();

    expect(result.status, TasteDataLoadStatus.loaded);
    expect(result.data?.tastes.length, MockData.tastes.length);
    expect(result.data?.onboardingComplete, isTrue);
  });

  test('migrates legacy v1 data without deleting the original', () async {
    final data = sampleData();
    final legacy = jsonEncode({
      'tastes': data.tastes.map((item) => item.toJson()).toList(),
      'wantToMake': const [],
      'madeRecords': const [],
      'preferences': data.preferences.toJson(),
      'onboardingComplete': data.onboardingComplete,
    });
    SharedPreferences.setMockInitialValues({
      'taste_archive_user_data_v1': legacy,
    });

    final result = await LocalTasteRepository().load();
    final sharedPreferences = await SharedPreferences.getInstance();

    expect(result.status, TasteDataLoadStatus.migrated);
    expect(result.data?.tastes.length, MockData.tastes.length);
    expect(sharedPreferences.getString('taste_archive_user_data_v1'), legacy);
    expect(
      sharedPreferences.getString('taste_archive_user_data_v2'),
      isNotNull,
    );
  });

  test('recovers the last valid snapshot when primary data is corrupted',
      () async {
    final repository = LocalTasteRepository();
    final first = sampleData(onboardingComplete: false);
    final second = sampleData(onboardingComplete: true);
    await repository.save(first);
    await repository.save(second);
    final sharedPreferences = await SharedPreferences.getInstance();
    await sharedPreferences.setString(
      'taste_archive_user_data_v2',
      '{not-valid-json',
    );

    final result = await repository.load();

    expect(result.status, TasteDataLoadStatus.recovered);
    expect(result.data?.onboardingComplete, isFalse);
    expect(
      sharedPreferences.getString('taste_archive_user_data_v2_corrupted'),
      '{not-valid-json',
    );
  });

  test('reports an explicit failure while preserving unrecoverable raw data',
      () async {
    SharedPreferences.setMockInitialValues({
      'taste_archive_user_data_v2': '{not-valid-json',
    });
    final repository = LocalTasteRepository();

    final result = await repository.load();
    final sharedPreferences = await SharedPreferences.getInstance();

    expect(result.status, TasteDataLoadStatus.failed);
    expect(result.data, isNull);
    expect(
      sharedPreferences.getString('taste_archive_user_data_v2_corrupted'),
      '{not-valid-json',
    );
  });
}
