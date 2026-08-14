enum CookingLevel {
  rarely('I rarely cook', '맛을 기록하러 왔어요'),
  starting('Just Starting', '간단한 토스트와 계란 요리가 편해요'),
  comfortable('Comfortable', '레시피를 보고 대부분 따라 만들 수 있어요'),
  confident('Confident', '재료를 바꾸고 레시피를 응용할 수 있어요');

  const CookingLevel(this.label, this.koreanDescription);
  final String label;
  final String koreanDescription;
}

class UserPreferences {
  const UserPreferences({
    required this.cookingLevel,
    required this.preferredMaxCookingMinutes,
    required this.startingFlavorTagIds,
  });

  final CookingLevel cookingLevel;
  final int preferredMaxCookingMinutes;
  final List<String> startingFlavorTagIds;

  UserPreferences copyWith({
    CookingLevel? cookingLevel,
    int? preferredMaxCookingMinutes,
    List<String>? startingFlavorTagIds,
  }) {
    return UserPreferences(
      cookingLevel: cookingLevel ?? this.cookingLevel,
      preferredMaxCookingMinutes:
          preferredMaxCookingMinutes ?? this.preferredMaxCookingMinutes,
      startingFlavorTagIds: startingFlavorTagIds ?? this.startingFlavorTagIds,
    );
  }

  Map<String, dynamic> toJson() => {
        'cookingLevel': cookingLevel.name,
        'preferredMaxCookingMinutes': preferredMaxCookingMinutes,
        'startingFlavorTagIds': startingFlavorTagIds,
      };

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    return UserPreferences(
      cookingLevel: CookingLevel.values.firstWhere(
        (value) => value.name == json['cookingLevel'],
        orElse: () => CookingLevel.starting,
      ),
      preferredMaxCookingMinutes:
          json['preferredMaxCookingMinutes'] as int? ?? 30,
      startingFlavorTagIds:
          List<String>.from(json['startingFlavorTagIds'] as List? ?? const []),
    );
  }
}

class WantToMakeEntry {
  const WantToMakeEntry({required this.recipeId, required this.savedAt});
  final String recipeId;
  final DateTime savedAt;

  Map<String, dynamic> toJson() => {
        'recipeId': recipeId,
        'savedAt': savedAt.toIso8601String(),
      };

  factory WantToMakeEntry.fromJson(Map<String, dynamic> json) {
    return WantToMakeEntry(
      recipeId: json['recipeId'] as String,
      savedAt: DateTime.parse(json['savedAt'] as String),
    );
  }
}

class MadeRecord {
  const MadeRecord({
    required this.id,
    required this.recipeId,
    required this.madeAt,
    required this.imagePath,
    required this.rating,
    required this.memo,
    required this.wouldMakeAgain,
    required this.flavorTagIds,
    required this.textureTagIds,
  });

  final String id;
  final String recipeId;
  final DateTime madeAt;
  final String imagePath;
  final double rating;
  final String memo;
  final bool wouldMakeAgain;
  final List<String> flavorTagIds;
  final List<String> textureTagIds;

  Map<String, dynamic> toJson() => {
        'id': id,
        'recipeId': recipeId,
        'madeAt': madeAt.toIso8601String(),
        'imagePath': imagePath,
        'rating': rating,
        'memo': memo,
        'wouldMakeAgain': wouldMakeAgain,
        'flavorTagIds': flavorTagIds,
        'textureTagIds': textureTagIds,
      };

  factory MadeRecord.fromJson(Map<String, dynamic> json) {
    return MadeRecord(
      id: json['id'] as String,
      recipeId: json['recipeId'] as String,
      madeAt: DateTime.parse(json['madeAt'] as String),
      imagePath: json['imagePath'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      memo: json['memo'] as String? ?? '',
      wouldMakeAgain: json['wouldMakeAgain'] as bool? ?? false,
      flavorTagIds:
          List<String>.from(json['flavorTagIds'] as List? ?? const []),
      textureTagIds:
          List<String>.from(json['textureTagIds'] as List? ?? const []),
    );
  }
}
