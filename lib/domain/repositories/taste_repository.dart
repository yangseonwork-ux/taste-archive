import '../models/taste_entry.dart';
import '../models/user_data.dart';

class StoredUserData {
  const StoredUserData({
    required this.tastes,
    required this.wantToMake,
    required this.madeRecords,
    required this.preferences,
    required this.onboardingComplete,
  });

  final List<TasteEntry> tastes;
  final List<WantToMakeEntry> wantToMake;
  final List<MadeRecord> madeRecords;
  final UserPreferences preferences;
  final bool onboardingComplete;
}

abstract interface class TasteRepository {
  Future<StoredUserData?> load();
  Future<void> save(StoredUserData data);
}
