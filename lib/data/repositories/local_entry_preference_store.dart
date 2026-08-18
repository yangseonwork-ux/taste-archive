import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/repositories/entry_preference_store.dart';

class LocalEntryPreferenceStore implements EntryPreferenceStore {
  static const _guestAccessKey = 'taste_archive_guest_access_chosen_v1';

  @override
  Future<bool?> loadGuestAccessChosen() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_guestAccessKey);
  }

  @override
  Future<void> saveGuestAccessChosen(bool value) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setBool(_guestAccessKey, value);
    if (!saved) {
      throw StateError('진입 방식을 기기에 저장하지 못했어요.');
    }
  }
}
