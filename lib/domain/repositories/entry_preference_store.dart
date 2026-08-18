abstract interface class EntryPreferenceStore {
  Future<bool?> loadGuestAccessChosen();

  Future<void> saveGuestAccessChosen(bool value);
}
