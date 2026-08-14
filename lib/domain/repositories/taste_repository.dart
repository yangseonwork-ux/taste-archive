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

enum TasteDataLoadStatus {
  missing,
  loaded,
  migrated,
  recovered,
  failed,
}

class TasteDataLoadResult {
  const TasteDataLoadResult._({
    required this.status,
    this.data,
    this.message,
  });

  const TasteDataLoadResult.missing()
      : this._(status: TasteDataLoadStatus.missing);

  const TasteDataLoadResult.loaded(StoredUserData data)
      : this._(status: TasteDataLoadStatus.loaded, data: data);

  const TasteDataLoadResult.migrated(StoredUserData data, {String? message})
      : this._(
          status: TasteDataLoadStatus.migrated,
          data: data,
          message: message,
        );

  const TasteDataLoadResult.recovered(StoredUserData data, {String? message})
      : this._(
          status: TasteDataLoadStatus.recovered,
          data: data,
          message: message,
        );

  const TasteDataLoadResult.failed(String message)
      : this._(status: TasteDataLoadStatus.failed, message: message);

  final TasteDataLoadStatus status;
  final StoredUserData? data;
  final String? message;
}

class TastePersistenceException implements Exception {
  const TastePersistenceException(this.message);

  final String message;

  @override
  String toString() => 'TastePersistenceException: $message';
}

abstract interface class TasteRepository {
  Future<TasteDataLoadResult> load();
  Future<void> save(StoredUserData data);
}
