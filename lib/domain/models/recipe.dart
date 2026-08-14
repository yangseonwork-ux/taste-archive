enum RecipeDifficulty {
  easy('Easy', '쉬움'),
  medium('Medium', '보통'),
  confident('Confident', '도전');

  const RecipeDifficulty(this.label, this.koreanLabel);
  final String label;
  final String koreanLabel;
}

class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    required this.koreanDescription,
    required this.imagePath,
    required this.flavorTagIds,
    required this.textureTagIds,
    required this.difficulty,
    required this.cookingTimeMinutes,
    required this.ingredients,
    required this.steps,
    required this.requiredTools,
  });

  final String id;
  final String name;
  final String koreanDescription;
  final String imagePath;
  final List<String> flavorTagIds;
  final List<String> textureTagIds;
  final RecipeDifficulty difficulty;
  final int cookingTimeMinutes;
  final List<String> ingredients;
  final List<String> steps;
  final List<String> requiredTools;

  int get ingredientCount => ingredients.length;
}
