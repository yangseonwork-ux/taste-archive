import '../models/home_greeting.dart';
import '../models/recipe.dart';
import '../models/taste_entry.dart';
import '../models/taste_profile.dart';
import '../models/user_data.dart';

class HomeGreetingContext {
  const HomeGreetingContext({
    required this.now,
    required this.tastes,
    required this.madeRecords,
    required this.wantToMake,
    required this.recipes,
    required this.preferences,
    required this.profile,
    required this.recentMessageIds,
  });

  final DateTime now;
  final List<TasteEntry> tastes;
  final List<MadeRecord> madeRecords;
  final List<WantToMakeEntry> wantToMake;
  final List<Recipe> recipes;
  final UserPreferences preferences;
  final TasteProfile profile;
  final List<String> recentMessageIds;
}

class HomeGreetingService {
  const HomeGreetingService();

  HomeGreeting select(HomeGreetingContext context) {
    final facts = _GreetingFacts(context);
    final candidates =
        _candidates(facts).where((candidate) => candidate.eligible).toList()
          ..sort((a, b) {
            final byPriority = b.priority.compareTo(a.priority);
            return byPriority != 0
                ? byPriority
                : a.greeting.id.compareTo(b.greeting.id);
          });

    for (final candidate in candidates) {
      if (!context.recentMessageIds.contains(candidate.greeting.id)) {
        return candidate.greeting;
      }
    }
    return candidates.isEmpty
        ? _fallbackFor(facts.period)
        : candidates.first.greeting;
  }

  List<_GreetingCandidate> _candidates(_GreetingFacts f) {
    return [
      _candidate('46', 'Your taste starts here', '좋아하는 음식 하나만 남겨도 취향 발견이 시작돼요.',
          '기록 없음', f.experienceCount == 0, 300),
      _candidate('50', 'Welcome back', '그동안 만난 맛 중 아직 기억나는 순간부터 천천히 이어가세요.',
          '오랜만의 방문', f.daysSinceLastRecord >= 14, 290),
      _candidate(
          '49',
          'A new favorite, perhaps?',
          '평소와 다른 조합을 좋아했어요. 비슷한 맛을 조금 더 만나볼까요?',
          '새로운 Loved 조합',
          f.hasNewLovedCombination,
          280),
      _candidate(
          '48',
          'Your taste is evolving',
          '최근에는 이전보다 Fresh한 맛을 더 자주 선택하고 있어요.',
          '최근 Fresh 비중 증가',
          f.freshIsIncreasing,
          270),
      _candidate(
          '47',
          'A pattern is beginning',
          '몇 번의 기록만으로도 좋아하는 맛의 힌트가 보이기 시작했어요.',
          '초기 취향 데이터',
          f.experienceCount >= 3 && f.experienceCount <= 5,
          260),
      _candidate(
          '43',
          'Today had a lot of flavor',
          '오늘 남긴 기록들이 당신의 취향을 조금 더 또렷하게 만들었어요.',
          '오늘 여러 기록',
          f.todayTasteCount >= 2,
          255),
      _candidate('42', 'One taste saved today', '오늘의 맛 한 장면이 Archive에 잘 담겼어요.',
          '오늘 기록', f.todayTasteCount == 1, 250),
      _candidate('35', 'You made something worth remembering',
          '직접 만든 음식에서 좋았던 점을 한 줄만 남겨볼까요?', '최근 Made 기록', f.madeRecently, 245),
      _candidate(
          '36',
          'Maybe one more time',
          '다시 만들고 싶다고 남긴 음식이 있어요. 오늘 조금 다르게 시도해도 좋아요.',
          '다시 만들고 싶은 기록',
          f.hasWouldMakeAgain,
          240),
      _candidate(
          '37',
          'A small cooking possibility',
          '15분 안에 만들 수 있는 저장 메뉴가 있어요. 마음이 내킬 때 살펴보세요.',
          '15분 Want to Make',
          f.hasWantedWithin(15),
          235),
      _candidate(
          '38',
          'You have time for something good',
          '30분 정도로 완성할 수 있는 메뉴 중 취향에 가까운 것을 골라봤어요.',
          '30분 Want to Make',
          f.hasWantedWithin(30),
          230),
      _candidate(
          '39',
          'Keep dinner simple',
          '재료와 도구가 적은 메뉴부터 편안하게 시작해도 충분해요.',
          '편안한 요리 수준',
          f.period == _DayPeriod.evening &&
              f.isBeginningCook &&
              f.hasWantedRecipe,
          225),
      _candidate(
          '40',
          'Make it a little more yours',
          '좋아하는 맛을 중심으로 저장한 레시피를 가볍게 변형해보세요.',
          '자신 있는 요리 수준',
          f.period == _DayPeriod.evening &&
              f.preferences.cookingLevel == CookingLevel.confident &&
              f.hasWantedRecipe,
          225),
      _candidate(
          '19',
          'You loved something like this',
          '최근 마음에 들었던 맛과 닮은 점을 오늘 점심에서도 찾아보세요.',
          '최근 Loved 기록',
          f.period == _DayPeriod.lunch && f.hasRecentLoved,
          220),
      _candidate(
          '20',
          'If you feel like making something',
          '지금 가능한 시간에 맞는 간단한 메뉴가 저장되어 있어요.',
          'Want to Make 기록',
          f.period == _DayPeriod.lunch && f.hasWantedRecipe,
          215),
      _candidate(
          '10',
          'A small morning idea',
          '저장해둔 간단한 아침 메뉴를 오늘 가볍게 만들어볼 수도 있어요.',
          '간단한 저장 메뉴',
          f.period == _DayPeriod.morning && f.hasWantedWithin(15),
          215),
      _candidate(
          '30',
          'A small taste discovery',
          '익숙한 취향과 살짝 다른 조합 하나를 준비했어요.',
          '탐색 가능한 취향 데이터',
          f.period == _DayPeriod.afternoon &&
              f.profile.favoriteFlavorIds.isNotEmpty,
          205),
      _candidate(
          '5',
          'Your kind of morning',
          '커피와 고소한 맛의 조합을 자주 좋아했어요. 오늘의 한잔도 남겨보세요.',
          'Coffee + Nutty 기록',
          f.period == _DayPeriod.morning &&
              f.hasCoffee &&
              f.hasFlavor('nutty', 2),
          190),
      _candidate(
          '6',
          'Fresh, creamy, and easy',
          '과일과 요거트처럼 가벼운 조합이 잘 어울리는 아침이에요.',
          'Fresh + Creamy 기록',
          f.period == _DayPeriod.morning &&
              f.hasCombination('creamy', 'fresh', 2),
          190),
      _candidate(
          '8',
          'A familiar favorite',
          '최근 좋아했던 토스트처럼 편안한 맛으로 시작해도 좋아요.',
          '최근 Toast 기록',
          f.period == _DayPeriod.morning && f.hasRecentName(['toast', '토스트']),
          190),
      _candidate(
          '9',
          'What are you sipping today?',
          '오늘 아침의 음료에서는 어떤 맛이 가장 먼저 느껴지나요?',
          '음료 기록',
          f.period == _DayPeriod.morning &&
              f.hasCategory(TasteCategory.drink, 2),
          180),
      _candidate(
          '7',
          'Another morning to remember',
          '당신의 Taste Archive에는 아침의 맛이 차곡차곡 쌓이고 있어요.',
          '아침 작성 기록',
          f.period == _DayPeriod.morning && f.morningRecordCount >= 3,
          175),
      _candidate(
          '2',
          'A fresh morning',
          '상큼한 맛을 좋아하는 당신에게 잘 어울리는 아침이에요.',
          'Fresh 취향',
          f.period == _DayPeriod.morning && f.hasFlavor('fresh', 2),
          170),
      _candidate(
          '3',
          'Good morning!',
          '부드럽고 크리미한 한입으로 천천히 시작해볼까요?',
          'Creamy 취향',
          f.period == _DayPeriod.morning && f.hasFlavor('creamy', 2),
          170),
      _candidate(
          '4',
          'Start with a little crunch',
          '바삭한 식감이 기분 좋은 리듬을 만들어줄지도 몰라요.',
          '바삭한 식감 취향',
          f.period == _DayPeriod.morning &&
              f.hasAnyTexture(['crispy', 'crunchy'], 2),
          170),
      _candidate(
          '15',
          'Fresh with a little crunch',
          '상큼함과 바삭함이 함께 있는 메뉴를 탐색해보면 어떨까요?',
          'Fresh + Crunchy 취향',
          f.period == _DayPeriod.lunch &&
              f.hasFlavor('fresh', 2) &&
              f.hasAnyTexture(['crispy', 'crunchy'], 2),
          190),
      _candidate(
          '16',
          'Your noodle mood',
          '면 요리에서 좋아했던 맛과 식감이 조금씩 선명해지고 있어요.',
          '면 요리 기록',
          f.period == _DayPeriod.lunch &&
              f.hasName(['noodle', 'pasta', '면', '파스타'], 2),
          185),
      _candidate(
          '17',
          'A café taste worth keeping',
          '오늘 카페에서 만난 작은 맛의 순간도 충분히 기록할 만해요.',
          'Cafe 기록',
          f.period == _DayPeriod.lunch && f.hasCategory(TasteCategory.cafe, 2),
          180),
      _candidate(
          '18',
          'Notice one good detail',
          '점심을 먹으며 특히 좋았던 향이나 식감 하나만 남겨보세요.',
          '식감 데이터가 적음',
          f.period == _DayPeriod.lunch && f.textureEvidenceCount < 2,
          160),
      _candidate(
          '12',
          'A light lunch moment',
          '깔끔하고 가벼운 맛을 좋아하는 당신에게 어울리는 시간이에요.',
          'Fresh 취향',
          f.period == _DayPeriod.lunch && f.hasFlavor('fresh', 2),
          170),
      _candidate(
          '13',
          'Something savory?',
          '최근에는 깊고 짭짤한 맛에 마음이 자주 머물렀어요.',
          'Savory 취향',
          f.period == _DayPeriod.lunch && f.hasFlavor('savory', 2),
          170),
      _candidate(
          '14',
          'A little heat for lunch',
          '기분 좋은 매콤함이 당긴다면 오늘의 강도를 기록해보세요.',
          'Spicy 취향',
          f.period == _DayPeriod.lunch && f.hasFlavor('spicy', 2),
          170),
      _candidate(
          '25',
          'Your afternoon pairing',
          '커피와 크리미한 맛은 당신이 자주 저장한 조합이에요.',
          'Coffee + Creamy 기록',
          f.period == _DayPeriod.afternoon &&
              f.hasCoffee &&
              f.hasFlavor('creamy', 2),
          190),
      _candidate(
          '26',
          'Your dessert taste is taking shape',
          '좋아하는 디저트의 공통점이 조금씩 보이기 시작했어요.',
          'Dessert 기록',
          f.period == _DayPeriod.afternoon &&
              f.hasCategory(TasteCategory.dessert, 3),
          185),
      _candidate(
          '27',
          'Small bites tell a story',
          '자주 찾는 간식에도 당신의 취향이 선명하게 담겨 있어요.',
          'Snack 기록',
          f.period == _DayPeriod.afternoon &&
              f.hasCategory(TasteCategory.snack, 3),
          185),
      _candidate(
          '28',
          'A fruit-forward afternoon',
          '오늘은 좋아하는 과일 맛을 조금 다른 식감으로 만나볼까요?',
          '과일 기록',
          f.period == _DayPeriod.afternoon &&
              f.hasName(
                  ['fruit', 'peach', 'berry', 'apple', '과일', '복숭아', '베리', '사과'],
                  2),
          180),
      _candidate(
          '22',
          'Something gently sweet?',
          '당신은 진한 단맛보다 편안하게 이어지는 달콤함을 자주 좋아했어요.',
          'Sweet와 산뜻한 맛의 균형',
          f.period == _DayPeriod.afternoon && f.hasGentleSweetPattern,
          175),
      _candidate(
          '23',
          'A bright afternoon bite',
          '상큼한 맛이 오후의 분위기를 가볍게 바꿔줄지도 몰라요.',
          'Tangy 취향',
          f.period == _DayPeriod.afternoon && f.hasFlavor('tangy', 2),
          170),
      _candidate(
          '24',
          'A chewy little pause',
          '쫀득한 식감이 생각나는 오후라면 새로운 간식을 찾아보세요.',
          'Chewy 취향',
          f.period == _DayPeriod.afternoon && f.hasTexture('chewy', 2),
          170),
      _candidate(
          '29',
          'Anything taste especially good today?',
          '거창하지 않아도 괜찮아요. 기억하고 싶은 한입이면 충분해요.',
          '최근 기록 없음',
          f.period == _DayPeriod.afternoon && f.daysSinceLastRecord >= 3,
          165),
      _candidate(
          '34',
          'Savory with a crisp finish',
          '짭짤함과 바삭함은 당신이 만족한 기록에서 자주 만난 조합이에요.',
          'Savory + crisp 취향',
          f.period == _DayPeriod.evening &&
              f.hasFlavor('savory', 2) &&
              f.hasAnyTexture(['crispy', 'crunchy'], 2),
          190),
      _candidate(
          '32',
          'Something warm and familiar',
          '편안한 맛이 필요한 저녁이라면 익숙한 취향부터 살펴보세요.',
          '편안한 Savory 취향',
          f.period == _DayPeriod.evening && f.hasFlavor('savory', 2),
          175),
      _candidate(
          '33',
          'A richer evening mood',
          '진하고 부드러운 맛이 잘 어울리는 저녁이에요.',
          'Roasted + Creamy 취향',
          f.period == _DayPeriod.evening &&
              (f.hasFlavor('roasted', 2) || f.hasFlavor('creamy', 2)),
          170),
      _candidate(
          '44',
          'Something calm and warm',
          '차분한 향과 따뜻한 한잔이 어울리는 밤이에요.',
          '밤의 음료 기록',
          f.period == _DayPeriod.lateNight &&
              f.hasCategory(TasteCategory.drink, 1),
          170),
      _candidate(
          '45',
          'Maybe not just sweet',
          '단맛보다 상큼함이나 식감이 더 중요했는지 천천히 살펴보세요.',
          'Sweet 기록의 낮은 만족도',
          f.period == _DayPeriod.lateNight && f.sweetMayNotBePrimary,
          175),
      _candidate('1', 'Good morning!', '오늘은 어떤 맛의 순간을 간직하고 싶나요?', '아침 기본 문구',
          f.period == _DayPeriod.morning, 10),
      _candidate(
          '11',
          'How does lunch feel today?',
          '오늘의 점심에서 마음에 든 맛을 하나 발견해보세요.',
          '점심 기본 문구',
          f.period == _DayPeriod.lunch,
          10),
      _candidate('21', 'A little taste break', '잠시 쉬어가며 지금 생각나는 맛을 기록해도 좋아요.',
          '오후 기본 문구', f.period == _DayPeriod.afternoon, 10),
      _candidate('31', 'Good evening!', '오늘 하루에서 가장 기억에 남는 맛은 무엇이었나요?',
          '저녁 기본 문구', f.period == _DayPeriod.evening, 10),
      _candidate(
          '41',
          'A quiet taste to end the day',
          '오늘 좋았던 맛을 잊기 전에 가볍게 남겨보세요.',
          '밤 기본 문구',
          f.period == _DayPeriod.lateNight,
          10),
    ];
  }

  _GreetingCandidate _candidate(
    String id,
    String title,
    String description,
    String reason,
    bool eligible,
    int priority,
  ) {
    return _GreetingCandidate(
      greeting: HomeGreeting(
        id: id,
        title: title,
        description: description,
        reason: reason,
      ),
      eligible: eligible,
      priority: priority,
    );
  }

  HomeGreeting _fallbackFor(_DayPeriod period) {
    return switch (period) {
      _DayPeriod.morning => const HomeGreeting(
          id: '1',
          title: 'Good morning!',
          description: '오늘은 어떤 맛의 순간을 간직하고 싶나요?',
          reason: '아침 기본 문구'),
      _DayPeriod.lunch => const HomeGreeting(
          id: '11',
          title: 'How does lunch feel today?',
          description: '오늘의 점심에서 마음에 든 맛을 하나 발견해보세요.',
          reason: '점심 기본 문구'),
      _DayPeriod.afternoon => const HomeGreeting(
          id: '21',
          title: 'A little taste break',
          description: '잠시 쉬어가며 지금 생각나는 맛을 기록해도 좋아요.',
          reason: '오후 기본 문구'),
      _DayPeriod.evening => const HomeGreeting(
          id: '31',
          title: 'Good evening!',
          description: '오늘 하루에서 가장 기억에 남는 맛은 무엇이었나요?',
          reason: '저녁 기본 문구'),
      _DayPeriod.lateNight => const HomeGreeting(
          id: '41',
          title: 'A quiet taste to end the day',
          description: '오늘 좋았던 맛을 잊기 전에 가볍게 남겨보세요.',
          reason: '밤 기본 문구'),
    };
  }
}

class _GreetingCandidate {
  const _GreetingCandidate({
    required this.greeting,
    required this.eligible,
    required this.priority,
  });

  final HomeGreeting greeting;
  final bool eligible;
  final int priority;
}

enum _DayPeriod { morning, lunch, afternoon, evening, lateNight }

class _GreetingFacts {
  _GreetingFacts(this.context)
      : tastes = [...context.tastes]
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  final HomeGreetingContext context;
  final List<TasteEntry> tastes;

  DateTime get now => context.now.toLocal();
  TasteProfile get profile => context.profile;
  UserPreferences get preferences => context.preferences;
  int get experienceCount =>
      tastes.where((taste) => taste.madeRecordId == null).length +
      context.madeRecords.length;

  _DayPeriod get period {
    final minuteOfDay = now.hour * 60 + now.minute;
    if (minuteOfDay >= 300 && minuteOfDay < 690) {
      return _DayPeriod.morning;
    }
    if (minuteOfDay >= 690 && minuteOfDay < 870) {
      return _DayPeriod.lunch;
    }
    if (minuteOfDay >= 870 && minuteOfDay < 1050) {
      return _DayPeriod.afternoon;
    }
    if (minuteOfDay >= 1050 && minuteOfDay < 1290) {
      return _DayPeriod.evening;
    }
    return _DayPeriod.lateNight;
  }

  int flavorCount(String id) =>
      _actualTastes.where((taste) => taste.flavorTagIds.contains(id)).length +
      context.madeRecords
          .where((record) => record.flavorTagIds.contains(id))
          .length;

  int textureCount(String id) =>
      _actualTastes.where((taste) => taste.textureTagIds.contains(id)).length +
      context.madeRecords
          .where((record) => record.textureTagIds.contains(id))
          .length;

  Iterable<TasteEntry> get _actualTastes =>
      tastes.where((taste) => taste.madeRecordId == null);

  bool hasFlavor(String id, int minimum) => flavorCount(id) >= minimum;
  bool hasTexture(String id, int minimum) => textureCount(id) >= minimum;
  bool hasAnyTexture(List<String> ids, int minimum) =>
      ids.fold<int>(0, (sum, id) => sum + textureCount(id)) >= minimum;

  bool hasCombination(String first, String second, int minimum) {
    final tasteCount = _actualTastes
        .where((taste) =>
            taste.flavorTagIds.contains(first) &&
            taste.flavorTagIds.contains(second))
        .length;
    final madeCount = context.madeRecords
        .where((record) =>
            record.flavorTagIds.contains(first) &&
            record.flavorTagIds.contains(second))
        .length;
    return tasteCount + madeCount >= minimum;
  }

  bool hasCategory(TasteCategory category, int minimum) =>
      tastes.where((taste) => taste.category == category).length >= minimum;

  bool hasName(List<String> terms, int minimum) =>
      tastes
          .where((taste) => terms.any(
              (term) => taste.name.toLowerCase().contains(term.toLowerCase())))
          .length >=
      minimum;

  bool hasRecentName(List<String> terms) => tastes.take(3).any((taste) => terms
      .any((term) => taste.name.toLowerCase().contains(term.toLowerCase())));

  int get todayTasteCount => tastes.where((taste) {
        final date = taste.createdAt.toLocal();
        return date.year == now.year &&
            date.month == now.month &&
            date.day == now.day;
      }).length;

  int get morningRecordCount => tastes.where((taste) {
        final hour = taste.createdAt.toLocal().hour;
        return hour >= 5 && hour < 12;
      }).length;

  int get daysSinceLastRecord {
    if (tastes.isEmpty) return 0;
    return now.difference(tastes.first.createdAt.toLocal()).inDays;
  }

  bool get madeRecently => context.madeRecords
      .any((record) => now.difference(record.madeAt.toLocal()).inDays <= 1);
  bool get hasWouldMakeAgain =>
      context.madeRecords.any((record) => record.wouldMakeAgain);
  bool get hasRecentLoved => tastes.take(5).any((taste) => taste.loved);
  bool get hasWantedRecipe => context.wantToMake.isNotEmpty;
  bool get isBeginningCook =>
      preferences.cookingLevel == CookingLevel.rarely ||
      preferences.cookingLevel == CookingLevel.starting;

  bool hasWantedWithin(int minutes) {
    final wantedIds = context.wantToMake.map((entry) => entry.recipeId).toSet();
    return context.recipes.any((recipe) =>
        wantedIds.contains(recipe.id) && recipe.cookingTimeMinutes <= minutes);
  }

  bool get hasCoffee => hasName(['coffee', '커피'], 1);
  int get textureEvidenceCount =>
      _actualTastes.where((taste) => taste.textureTagIds.isNotEmpty).length +
      context.madeRecords
          .where((record) => record.textureTagIds.isNotEmpty)
          .length;

  bool get hasGentleSweetPattern =>
      hasFlavor('sweet', 2) &&
      flavorCount('fresh') + flavorCount('tangy') >= flavorCount('sweet');

  bool get sweetMayNotBePrimary {
    final sweet = _actualTastes
        .where((taste) => taste.flavorTagIds.contains('sweet'))
        .toList();
    if (sweet.length < 2) return false;
    final lovedRatio =
        sweet.where((taste) => taste.loved).length / sweet.length;
    return lovedRatio < .5 &&
        flavorCount('fresh') + flavorCount('tangy') >= sweet.length;
  }

  bool get freshIsIncreasing {
    final actual = _actualTastes.toList();
    if (actual.length < 6) return false;
    final midpoint = actual.length ~/ 2;
    final recent = actual.take(midpoint).toList();
    final older = actual.skip(midpoint).toList();
    final recentRate =
        recent.where((taste) => taste.flavorTagIds.contains('fresh')).length /
            recent.length;
    final olderRate =
        older.where((taste) => taste.flavorTagIds.contains('fresh')).length /
            older.length;
    return recentRate >= olderRate + .25;
  }

  bool get hasNewLovedCombination {
    final loved = tastes.where((taste) => taste.loved).toList();
    if (loved.isEmpty) return false;
    final latest = loved.first;
    final latestTags = latest.flavorTagIds.toSet();
    if (latestTags.length < 2) return false;
    return tastes.skipWhile((taste) => taste.id != latest.id).skip(1).every(
          (taste) =>
              latestTags.intersection(taste.flavorTagIds.toSet()).length < 2,
        );
  }
}
