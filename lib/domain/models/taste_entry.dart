enum TasteCategory {
  food('Food', '음식'),
  snack('Snack', '간식'),
  dessert('Dessert', '디저트'),
  drink('Drink', '음료'),
  cafe('Cafe', '카페'),
  madeByMe('Made by Me', '직접 만든 음식');

  const TasteCategory(this.label, this.koreanLabel);
  final String label;
  final String koreanLabel;
}

class TasteExperienceDate {
  const TasteExperienceDate({
    required this.year,
    required this.month,
    this.day,
  })  : assert(month >= 1 && month <= 12),
        assert(day == null || (day >= 1 && day <= 31));

  factory TasteExperienceDate.fromLocalDateTime(DateTime value) {
    final local = value.toLocal();
    return TasteExperienceDate(
      year: local.year,
      month: local.month,
      day: local.day,
    );
  }

  factory TasteExperienceDate.fromJson(Map<String, dynamic> json) {
    final year = json['year'] as int;
    final month = json['month'] as int;
    final day = json['day'] as int?;
    if (year < 1 || month < 1 || month > 12) {
      throw const FormatException('Invalid experience year or month.');
    }
    final lastDay = DateTime(year, month + 1, 0).day;
    if (day != null && (day < 1 || day > lastDay)) {
      throw const FormatException('Invalid experience day.');
    }
    return TasteExperienceDate(year: year, month: month, day: day);
  }

  final int year;
  final int month;
  final int? day;

  bool get hasExactDay => day != null;

  DateTime get sortDate => DateTime(year, month, day ?? 1);

  String get koreanLabel =>
      day == null ? '$year년 $month월' : '$year년 $month월 ${day!}일';

  TasteExperienceDate copyWith({
    int? year,
    int? month,
    int? day,
    bool clearDay = false,
  }) {
    return TasteExperienceDate(
      year: year ?? this.year,
      month: month ?? this.month,
      day: clearDay ? null : (day ?? this.day),
    );
  }

  Map<String, dynamic> toJson() => {
        'year': year,
        'month': month,
        if (day != null) 'day': day,
      };
}

class TasteEntry {
  const TasteEntry({
    required this.id,
    required this.name,
    required this.imagePath,
    required this.category,
    required this.flavorTagIds,
    required this.textureTagIds,
    required this.source,
    required this.memo,
    required this.loved,
    required this.rating,
    required this.experienceDate,
    required this.createdAt,
    this.recipeId,
    this.madeRecordId,
  });

  final String id;
  final String name;
  final String imagePath;
  final TasteCategory category;
  final List<String> flavorTagIds;
  final List<String> textureTagIds;
  final String source;
  final String memo;
  final bool loved;
  final double? rating;
  final TasteExperienceDate experienceDate;
  final DateTime createdAt;
  final String? recipeId;
  final String? madeRecordId;

  bool get isAssetImage => imagePath.startsWith('assets/');

  TasteEntry copyWith({
    String? name,
    String? imagePath,
    TasteCategory? category,
    List<String>? flavorTagIds,
    List<String>? textureTagIds,
    String? source,
    String? memo,
    bool? loved,
    double? rating,
    TasteExperienceDate? experienceDate,
  }) {
    return TasteEntry(
      id: id,
      name: name ?? this.name,
      imagePath: imagePath ?? this.imagePath,
      category: category ?? this.category,
      flavorTagIds: flavorTagIds ?? this.flavorTagIds,
      textureTagIds: textureTagIds ?? this.textureTagIds,
      source: source ?? this.source,
      memo: memo ?? this.memo,
      loved: loved ?? this.loved,
      rating: rating ?? this.rating,
      experienceDate: experienceDate ?? this.experienceDate,
      createdAt: createdAt,
      recipeId: recipeId,
      madeRecordId: madeRecordId,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'imagePath': imagePath,
        'category': category.name,
        'flavorTagIds': flavorTagIds,
        'textureTagIds': textureTagIds,
        'source': source,
        'memo': memo,
        'loved': loved,
        'rating': rating,
        'experienceDate': experienceDate.toJson(),
        // Kept for older cloud clients. When the exact day is unknown the
        // legacy representation uses the first day of the month, while v2
        // clients read experienceDate above and preserve the missing day.
        'experiencedAt': experienceDate.sortDate.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'recipeId': recipeId,
        'madeRecordId': madeRecordId,
      };

  factory TasteEntry.fromJson(Map<String, dynamic> json) {
    return TasteEntry(
      id: json['id'] as String,
      name: json['name'] as String,
      imagePath: json['imagePath'] as String,
      category: TasteCategory.values.firstWhere(
        (value) => value.name == json['category'],
        orElse: () => TasteCategory.food,
      ),
      flavorTagIds:
          List<String>.from(json['flavorTagIds'] as List? ?? const []),
      textureTagIds:
          List<String>.from(json['textureTagIds'] as List? ?? const []),
      source: json['source'] as String? ?? '',
      memo: json['memo'] as String? ?? '',
      loved: json['loved'] as bool? ?? false,
      rating: (json['rating'] as num?)?.toDouble(),
      experienceDate: json['experienceDate'] is Map
          ? TasteExperienceDate.fromJson(
              Map<String, dynamic>.from(json['experienceDate'] as Map),
            )
          : TasteExperienceDate.fromLocalDateTime(
              DateTime.parse(json['experiencedAt'] as String),
            ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      recipeId: json['recipeId'] as String?,
      madeRecordId: json['madeRecordId'] as String?,
    );
  }
}
