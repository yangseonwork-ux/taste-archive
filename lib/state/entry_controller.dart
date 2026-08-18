import 'package:flutter/foundation.dart';

import '../domain/repositories/entry_preference_store.dart';

class EntryController extends ChangeNotifier {
  EntryController({required EntryPreferenceStore store}) : _store = store;

  final EntryPreferenceStore _store;

  bool isLoading = true;
  bool guestAccessChosen = false;
  String? message;

  Future<void> initialize() async {
    try {
      final stored = await _store.loadGuestAccessChosen();
      guestAccessChosen = stored ?? false;
    } catch (_) {
      guestAccessChosen = false;
      message = '진입 설정을 불러오지 못했어요.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> continueAsGuest() async {
    try {
      await _store.saveGuestAccessChosen(true);
      guestAccessChosen = true;
      message = null;
      notifyListeners();
      return true;
    } catch (_) {
      message = '게스트 설정을 저장하지 못했어요. 다시 시도해주세요.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> requireAccessChoice() async {
    try {
      await _store.saveGuestAccessChosen(false);
      guestAccessChosen = false;
      message = null;
      notifyListeners();
      return true;
    } catch (_) {
      message = '로그아웃 상태를 저장하지 못했어요.';
      notifyListeners();
      return false;
    }
  }
}
