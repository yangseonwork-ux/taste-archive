import 'package:flutter_test/flutter_test.dart';
import 'package:taste_archive/domain/repositories/entry_preference_store.dart';
import 'package:taste_archive/state/entry_controller.dart';

class _MemoryEntryStore implements EntryPreferenceStore {
  bool? value;

  @override
  Future<bool?> loadGuestAccessChosen() async => value;

  @override
  Future<void> saveGuestAccessChosen(bool value) async {
    this.value = value;
  }
}

void main() {
  test('new users must choose an account or guest entry mode', () async {
    final store = _MemoryEntryStore();
    final controller = EntryController(store: store);

    await controller.initialize();

    expect(controller.isLoading, isFalse);
    expect(controller.guestAccessChosen, isFalse);
  });

  test('guest choice persists and logout returns to the access choice',
      () async {
    final store = _MemoryEntryStore();
    final controller = EntryController(store: store);

    await controller.initialize();
    expect(await controller.continueAsGuest(), isTrue);
    expect(store.value, isTrue);
    expect(await controller.requireAccessChoice(), isTrue);
    expect(controller.guestAccessChosen, isFalse);
    expect(store.value, isFalse);
  });
}
