import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/utils/id_generator.dart';
import '../data/mock/mock_data.dart';
import '../domain/models/recipe.dart';
import '../domain/models/taste_entry.dart';
import '../domain/models/taste_profile.dart';
import '../domain/models/user_data.dart';
import '../domain/repositories/taste_repository.dart';
import '../domain/services/recommendation_engine.dart';
import '../domain/services/taste_profile_calculator.dart';

class AppState extends ChangeNotifier {
  AppState({
    required TasteRepository repository,
    TasteProfileCalculator profileCalculator = const TasteProfileCalculator(),
    RecommendationEngine recommendationEngine =
        const RuleBasedRecommendationEngine(),
  })  : _repository = repository,
        _profileCalculator = profileCalculator,
        _recommendationEngine = recommendationEngine;

  final TasteRepository _repository;
  final TasteProfileCalculator _profileCalculator;
  final RecommendationEngine _recommendationEngine;

  bool isLoading = true;
  bool onboardingComplete = false;
  List<TasteEntry> tastes = [];
  List<WantToMakeEntry> wantToMake = [];
  List<MadeRecord> madeRecords = [];
  UserPreferences preferences = const UserPreferences(
    cookingLevel: CookingLevel.starting,
    preferredMaxCookingMinutes: 30,
    startingFlavorTagIds: [],
  );

  List<Recipe> get recipes => MockData.recipes;

  TasteProfile get tasteProfile => _profileCalculator.calculate(
        tastes: tastes,
        madeRecords: madeRecords,
        preferences: preferences,
        wantToMake: wantToMake,
        recipeFlavorTags: {
          for (final recipe in recipes) recipe.id: recipe.flavorTagIds,
        },
      );

  List<RecommendationResult> recommendations({
    int? availableTimeMinutes,
    bool makeNow = false,
  }) {
    return _recommendationEngine.recommend(
      recipes,
      RecommendationContext(
        profile: tasteProfile,
        preferences: preferences,
        availableTimeMinutes:
            availableTimeMinutes ?? preferences.preferredMaxCookingMinutes,
        makeNow: makeNow,
      ),
    );
  }

  Future<void> initialize() async {
    final stored = await _repository.load();
    if (stored == null) {
      tastes = List.of(MockData.tastes);
    } else {
      tastes = stored.tastes;
      wantToMake = stored.wantToMake;
      madeRecords = stored.madeRecords;
      preferences = stored.preferences;
      onboardingComplete = stored.onboardingComplete;
    }
    isLoading = false;
    notifyListeners();
  }

  Future<void> completeOnboarding(UserPreferences value) async {
    preferences = value;
    onboardingComplete = true;
    notifyListeners();
    await _save();
  }

  Future<void> addTaste(TasteEntry entry) async {
    tastes = [entry, ...tastes];
    notifyListeners();
    await _save();
  }

  Future<void> updateTaste(TasteEntry entry) async {
    tastes = tastes.map((item) => item.id == entry.id ? entry : item).toList();
    notifyListeners();
    await _save();
  }

  Future<void> deleteTaste(String id) async {
    tastes = tastes.where((item) => item.id != id).toList();
    notifyListeners();
    await _save();
  }

  Future<void> toggleLoved(TasteEntry entry) {
    return updateTaste(entry.copyWith(loved: !entry.loved));
  }

  bool wantsToMake(String recipeId) {
    return wantToMake.any((entry) => entry.recipeId == recipeId);
  }

  Future<void> toggleWantToMake(String recipeId) async {
    if (wantsToMake(recipeId)) {
      wantToMake =
          wantToMake.where((entry) => entry.recipeId != recipeId).toList();
    } else {
      wantToMake = [
        WantToMakeEntry(recipeId: recipeId, savedAt: DateTime.now()),
        ...wantToMake,
      ];
    }
    notifyListeners();
    await _save();
  }

  Future<void> addMadeRecord({
    required Recipe recipe,
    required double rating,
    required String memo,
    required bool wouldMakeAgain,
    String imagePath = '',
  }) async {
    final record = MadeRecord(
      id: IdGenerator.create('made'),
      recipeId: recipe.id,
      madeAt: DateTime.now(),
      imagePath: imagePath,
      rating: rating,
      memo: memo,
      wouldMakeAgain: wouldMakeAgain,
      flavorTagIds: recipe.flavorTagIds,
      textureTagIds: recipe.textureTagIds,
    );
    madeRecords = [record, ...madeRecords];
    tastes = [
      TasteEntry(
        id: IdGenerator.create('taste'),
        name: recipe.name,
        imagePath: imagePath.isEmpty ? recipe.imagePath : imagePath,
        category: TasteCategory.madeByMe,
        flavorTagIds: recipe.flavorTagIds,
        textureTagIds: recipe.textureTagIds,
        source: 'Made by Me',
        memo: memo,
        loved: wouldMakeAgain,
        rating: rating,
        experiencedAt: DateTime.now(),
        createdAt: DateTime.now(),
        recipeId: recipe.id,
        madeRecordId: record.id,
      ),
      ...tastes,
    ];
    wantToMake =
        wantToMake.where((entry) => entry.recipeId != recipe.id).toList();
    notifyListeners();
    await _save();
  }

  Future<void> updatePreferences(UserPreferences value) async {
    preferences = value;
    notifyListeners();
    await _save();
  }

  Future<void> _save() {
    return _repository.save(
      StoredUserData(
        tastes: tastes,
        wantToMake: wantToMake,
        madeRecords: madeRecords,
        preferences: preferences,
        onboardingComplete: onboardingComplete,
      ),
    );
  }
}
