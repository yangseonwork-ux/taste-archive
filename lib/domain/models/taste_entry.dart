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
    required this.experiencedAt,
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
  final DateTime experiencedAt;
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
      experiencedAt: experiencedAt,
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
        'experiencedAt': experiencedAt.toIso8601String(),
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
      experiencedAt: DateTime.parse(json['experiencedAt'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      recipeId: json['recipeId'] as String?,
      madeRecordId: json['madeRecordId'] as String?,
    );
  }
}
