import '../../domain/models/taste_entry.dart';
import '../../domain/models/user_data.dart';
import '../../domain/repositories/taste_repository.dart';

class StoredUserDataCodec {
  const StoredUserDataCodec();

  Map<String, dynamic> encode(StoredUserData data) {
    return {
      'tastes': data.tastes.map((item) => item.toJson()).toList(),
      'wantToMake': data.wantToMake.map((item) => item.toJson()).toList(),
      'madeRecords': data.madeRecords.map((item) => item.toJson()).toList(),
      'preferences': data.preferences.toJson(),
      'onboardingComplete': data.onboardingComplete,
    };
  }

  StoredUserData decode(Map<String, dynamic> json) {
    return StoredUserData(
      tastes: (json['tastes'] as List? ?? const [])
          .map((item) => TasteEntry.fromJson(item as Map<String, dynamic>))
          .toList(),
      wantToMake: (json['wantToMake'] as List? ?? const [])
          .map(
            (item) => WantToMakeEntry.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      madeRecords: (json['madeRecords'] as List? ?? const [])
          .map((item) => MadeRecord.fromJson(item as Map<String, dynamic>))
          .toList(),
      preferences: UserPreferences.fromJson(
        json['preferences'] as Map<String, dynamic>? ?? const {},
      ),
      onboardingComplete: json['onboardingComplete'] as bool? ?? false,
    );
  }
}
