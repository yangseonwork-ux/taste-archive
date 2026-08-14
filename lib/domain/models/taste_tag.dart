enum TasteTagType { flavor, texture }

enum TasteTagGroup { coolBright, softRounded, deepWarm, texture }

class TasteTag {
  const TasteTag({
    required this.id,
    required this.label,
    required this.koreanLabel,
    required this.type,
    required this.group,
  });

  final String id;
  final String label;
  final String koreanLabel;
  final TasteTagType type;
  final TasteTagGroup group;
}

abstract final class TasteTags {
  static const fresh = TasteTag(
    id: 'fresh',
    label: 'Fresh',
    koreanLabel: '상큼한',
    type: TasteTagType.flavor,
    group: TasteTagGroup.coolBright,
  );
  static const tangy = TasteTag(
    id: 'tangy',
    label: 'Tangy',
    koreanLabel: '새콤한',
    type: TasteTagType.flavor,
    group: TasteTagGroup.coolBright,
  );
  static const creamy = TasteTag(
    id: 'creamy',
    label: 'Creamy',
    koreanLabel: '크리미한',
    type: TasteTagType.flavor,
    group: TasteTagGroup.softRounded,
  );
  static const sweet = TasteTag(
    id: 'sweet',
    label: 'Sweet',
    koreanLabel: '달콤한',
    type: TasteTagType.flavor,
    group: TasteTagGroup.softRounded,
  );
  static const nutty = TasteTag(
    id: 'nutty',
    label: 'Nutty',
    koreanLabel: '고소한',
    type: TasteTagType.flavor,
    group: TasteTagGroup.softRounded,
  );
  static const savory = TasteTag(
    id: 'savory',
    label: 'Savory',
    koreanLabel: '감칠맛',
    type: TasteTagType.flavor,
    group: TasteTagGroup.deepWarm,
  );
  static const spicy = TasteTag(
    id: 'spicy',
    label: 'Spicy',
    koreanLabel: '매콤한',
    type: TasteTagType.flavor,
    group: TasteTagGroup.deepWarm,
  );
  static const roasted = TasteTag(
    id: 'roasted',
    label: 'Roasted',
    koreanLabel: '구운 풍미',
    type: TasteTagType.flavor,
    group: TasteTagGroup.deepWarm,
  );

  static const crispy = TasteTag(
    id: 'crispy',
    label: 'Crispy',
    koreanLabel: '바삭한',
    type: TasteTagType.texture,
    group: TasteTagGroup.texture,
  );
  static const soft = TasteTag(
    id: 'soft',
    label: 'Soft',
    koreanLabel: '부드러운',
    type: TasteTagType.texture,
    group: TasteTagGroup.texture,
  );
  static const chewy = TasteTag(
    id: 'chewy',
    label: 'Chewy',
    koreanLabel: '쫄깃한',
    type: TasteTagType.texture,
    group: TasteTagGroup.texture,
  );
  static const crunchy = TasteTag(
    id: 'crunchy',
    label: 'Crunchy',
    koreanLabel: '아삭한',
    type: TasteTagType.texture,
    group: TasteTagGroup.texture,
  );
  static const silky = TasteTag(
    id: 'silky',
    label: 'Silky',
    koreanLabel: '매끄러운',
    type: TasteTagType.texture,
    group: TasteTagGroup.texture,
  );

  static const flavors = [
    fresh,
    tangy,
    creamy,
    sweet,
    nutty,
    savory,
    spicy,
    roasted,
  ];

  static const textures = [crispy, soft, chewy, crunchy, silky];
  static const all = [...flavors, ...textures];

  static TasteTag byId(String id) {
    return all.firstWhere(
      (tag) => tag.id == id,
      orElse: () => fresh,
    );
  }
}
