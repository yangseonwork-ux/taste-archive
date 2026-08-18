import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/utils/id_generator.dart';
import '../domain/models/recipe.dart';
import '../domain/models/taste_entry.dart';
import '../domain/models/taste_insight.dart';
import '../domain/models/taste_profile.dart';
import '../domain/models/user_data.dart';
import '../domain/repositories/recipe_repository.dart';
import '../domain/repositories/taste_repository.dart';
import '../domain/services/recommendation_engine.dart';
import '../domain/services/taste_profile_calculator.dart';
import '../domain/services/taste_insight_calculator.dart';

class AppState extends ChangeNotifier {
  AppState({
    required TasteRepository repository,
    required RecipeRepository recipeRepository,
    TasteProfileCalculator profileCalculator = const TasteProfileCalculator(),
    TasteInsightCalculator insightCalculator = const TasteInsightCalculator(),
    RecommendationEngine recommendationEngine =
        const RuleBasedRecommendationEngine(),
  })  : _repository = repository,
        _recipeRepository = recipeRepository,
        _profileCalculator = profileCalculator,
        _insightCalculator = insightCalculator,
        _recommendationEngine = recommendationEngine;

  final TasteRepository _repository;
  final RecipeRepository _recipeRepository;
  final TasteProfileCalculator _profileCalculator;
  final TasteInsightCalculator _insightCalculator;
  final RecommendationEngine _recommendationEngine;

  bool isLoading = true;
  bool onboardingComplete = false;
  String? persistenceMessage;
  int dataRevision = 0;
  List<TasteEntry> tastes = [];
  List<Recipe> recipes = [];
  List<WantToMakeEntry> wantToMake = [];
  List<MadeRecord> madeRecords = [];
  UserPreferences preferences = const UserPreferences(
    cookingLevel: CookingLevel.starting,
    preferredMaxCookingMinutes: 30,
    startingFlavorTagIds: [],
  );

  TasteProfile get tasteProfile => _profileCalculator.calculate(
        tastes: tastes,
        madeRecords: madeRecords,
        preferences: preferences,
        wantToMake: wantToMake,
        recipeFlavorTags: {
          for (final recipe in recipes) recipe.id: recipe.flavorTagIds,
        },
      );

  TasteInsight get tasteInsight => _insightCalculator.calculate(
        tastes: tastes,
        madeRecords: madeRecords,
        profile: tasteProfile,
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
    final loadResult = await _repository.load();
    recipes = await _recipeRepository.loadAll();
    final stored = loadResult.data;
    if (stored == null) {
      tastes = [];
    } else {
      tastes = stored.tastes;
      wantToMake = stored.wantToMake;
      madeRecords = stored.madeRecords;
      preferences = stored.preferences;
      onboardingComplete = stored.onboardingComplete;
    }
    persistenceMessage = loadResult.message;
    isLoading = false;
    notifyListeners();
  }

  Future<bool> completeOnboarding(UserPreferences value) {
    return _commit(() {
      preferences = value;
      onboardingComplete = true;
    });
  }

  Future<bool> addTaste(TasteEntry entry) {
    return _commit(() => tastes = [entry, ...tastes]);
  }

  Future<bool> updateTaste(TasteEntry entry) {
    return _commit(() {
      tastes =
          tastes.map((item) => item.id == entry.id ? entry : item).toList();
    });
  }

  Future<bool> deleteTaste(String id) {
    return _commit(() {
      tastes = tastes.where((item) => item.id != id).toList();
    });
  }

  Future<bool> toggleLoved(TasteEntry entry) {
    return updateTaste(entry.copyWith(loved: !entry.loved));
  }

  bool wantsToMake(String recipeId) {
    return wantToMake.any((entry) => entry.recipeId == recipeId);
  }

  Future<bool> toggleWantToMake(String recipeId) {
    return _commit(() {
      if (wantsToMake(recipeId)) {
        wantToMake =
            wantToMake.where((entry) => entry.recipeId != recipeId).toList();
      } else {
        wantToMake = [
          WantToMakeEntry(recipeId: recipeId, savedAt: DateTime.now()),
          ...wantToMake,
        ];
      }
    });
  }

  Future<bool> addMadeRecord({
    required Recipe recipe,
    required double rating,
    required String memo,
    required bool wouldMakeAgain,
    String imagePath = '',
  }) {
    final now = DateTime.now();
    final record = MadeRecord(
      id: IdGenerator.create('made'),
      recipeId: recipe.id,
      madeAt: now,
      imagePath: imagePath,
      rating: rating,
      memo: memo,
      wouldMakeAgain: wouldMakeAgain,
      flavorTagIds: recipe.flavorTagIds,
      textureTagIds: recipe.textureTagIds,
    );
    return _commit(() {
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
          experienceDate: TasteExperienceDate.fromLocalDateTime(now),
          createdAt: now,
          recipeId: recipe.id,
          madeRecordId: record.id,
        ),
        ...tastes,
      ];
      wantToMake =
          wantToMake.where((entry) => entry.recipeId != recipe.id).toList();
    });
  }

  Future<bool> updatePreferences(UserPreferences value) {
    return _commit(() => preferences = value);
  }

  Future<bool> _commit(void Function() mutation) async {
    final previous = snapshot();
    mutation();
    try {
      await _repository.save(snapshot());
      persistenceMessage = null;
      dataRevision++;
      notifyListeners();
      return true;
    } on TastePersistenceException catch (error) {
      _restore(previous);
      persistenceMessage = error.message;
      notifyListeners();
      return false;
    } catch (_) {
      _restore(previous);
      persistenceMessage = '변경 내용을 저장하는 중 예상하지 못한 문제가 생겼어요.';
      notifyListeners();
      return false;
    }
  }

  StoredUserData snapshot() {
    return StoredUserData(
      tastes: List.of(tastes),
      wantToMake: List.of(wantToMake),
      madeRecords: List.of(madeRecords),
      preferences: preferences,
      onboardingComplete: onboardingComplete,
    );
  }

  Future<bool> applySyncedData(StoredUserData data) async {
    final previous = snapshot();
    try {
      await _repository.save(data);
      _restore(data);
      persistenceMessage = null;
      dataRevision++;
      notifyListeners();
      return true;
    } on TastePersistenceException catch (error) {
      _restore(previous);
      persistenceMessage = error.message;
      notifyListeners();
      return false;
    } catch (_) {
      _restore(previous);
      persistenceMessage = '동기화한 데이터를 기기에 저장하지 못했어요.';
      notifyListeners();
      return false;
    }
  }

  void _restore(StoredUserData data) {
    tastes = data.tastes;
    wantToMake = data.wantToMake;
    madeRecords = data.madeRecords;
    preferences = data.preferences;
    onboardingComplete = data.onboardingComplete;
  }
}
