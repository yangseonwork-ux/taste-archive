class TasteInsight {
  const TasteInsight({
    required this.tagIds,
    required this.evidenceCount,
  });

  const TasteInsight.empty()
      : tagIds = const [],
        evidenceCount = 0;

  final List<String> tagIds;
  final int evidenceCount;

  bool get hasEvidence => tagIds.isNotEmpty && evidenceCount > 0;
  bool get isCombination => tagIds.length > 1;
}
