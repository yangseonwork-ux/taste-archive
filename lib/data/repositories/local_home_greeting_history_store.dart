import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/repositories/home_greeting_history_store.dart';

class LocalHomeGreetingHistoryStore implements HomeGreetingHistoryStore {
  static const _key = 'taste_archive_home_greeting_history_v1';

  @override
  Future<List<String>> loadRecentIds() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getStringList(_key) ?? const [];
  }

  @override
  Future<void> saveRecentIds(List<String> ids) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(_key, ids.take(5).toList());
  }
}
