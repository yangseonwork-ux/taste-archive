import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/taste_entry.dart';
import '../../domain/models/user_data.dart';
import '../../domain/repositories/taste_repository.dart';

class LocalTasteRepository implements TasteRepository {
  static const _key = 'taste_archive_user_data_v1';

  @override
  Future<StoredUserData?> load() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_key);
    if (raw == null || raw.isEmpty) return null;

    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return StoredUserData(
        tastes: (json['tastes'] as List? ?? const [])
            .map((item) => TasteEntry.fromJson(item as Map<String, dynamic>))
            .toList(),
        wantToMake: (json['wantToMake'] as List? ?? const [])
            .map((item) =>
                WantToMakeEntry.fromJson(item as Map<String, dynamic>))
            .toList(),
        madeRecords: (json['madeRecords'] as List? ?? const [])
            .map((item) => MadeRecord.fromJson(item as Map<String, dynamic>))
            .toList(),
        preferences: UserPreferences.fromJson(
          json['preferences'] as Map<String, dynamic>? ?? const {},
        ),
        onboardingComplete: json['onboardingComplete'] as bool? ?? false,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> save(StoredUserData data) async {
    final preferences = await SharedPreferences.getInstance();
    final json = {
      'tastes': data.tastes.map((item) => item.toJson()).toList(),
      'wantToMake': data.wantToMake.map((item) => item.toJson()).toList(),
      'madeRecords': data.madeRecords.map((item) => item.toJson()).toList(),
      'preferences': data.preferences.toJson(),
      'onboardingComplete': data.onboardingComplete,
    };
    await preferences.setString(_key, jsonEncode(json));
  }
}
