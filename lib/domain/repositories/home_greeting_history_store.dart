abstract interface class HomeGreetingHistoryStore {
  Future<List<String>> loadRecentIds();

  Future<void> saveRecentIds(List<String> ids);
}
