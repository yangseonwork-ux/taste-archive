import 'package:flutter/foundation.dart';

import '../domain/models/home_greeting.dart';
import '../domain/repositories/home_greeting_history_store.dart';
import '../domain/services/home_greeting_service.dart';
import 'app_state.dart';

class HomeGreetingController extends ChangeNotifier {
  HomeGreetingController({
    required AppState appState,
    required HomeGreetingHistoryStore historyStore,
    HomeGreetingService service = const HomeGreetingService(),
    DateTime Function()? clock,
  })  : _appState = appState,
        _historyStore = historyStore,
        _service = service,
        _clock = clock ?? DateTime.now;

  final AppState _appState;
  final HomeGreetingHistoryStore _historyStore;
  final HomeGreetingService _service;
  final DateTime Function() _clock;

  HomeGreeting greeting = const HomeGreeting(
    id: '1',
    title: 'Good morning!',
    description: '오늘은 어떤 맛의 순간을 간직하고 싶나요?',
    reason: '초기 기본 문구',
  );
  List<String> _recentIds = [];
  int _observedRevision = 0;
  String? _lastRecordedExposureId;

  Future<void> initialize() async {
    _recentIds = await _historyStore.loadRecentIds();
    _observedRevision = _appState.dataRevision;
    _appState.addListener(_handleAppStateChange);
    refresh();
  }

  void refresh() {
    final next = _service.select(HomeGreetingContext(
      now: _clock(),
      tastes: _appState.tastes,
      madeRecords: _appState.madeRecords,
      wantToMake: _appState.wantToMake,
      recipes: _appState.recipes,
      preferences: _appState.preferences,
      profile: _appState.tasteProfile,
      recentMessageIds: _recentIds,
    ));
    greeting = next;
    notifyListeners();
  }

  Future<void> recordCurrentExposure() async {
    final id = greeting.id;
    if (_lastRecordedExposureId == id) return;
    _lastRecordedExposureId = id;
    _recentIds = [id, ..._recentIds.where((recentId) => recentId != id)]
        .take(5)
        .toList();
    await _historyStore.saveRecentIds(_recentIds);
  }

  void _handleAppStateChange() {
    if (_observedRevision == _appState.dataRevision) return;
    _observedRevision = _appState.dataRevision;
    refresh();
  }

  @override
  void dispose() {
    _appState.removeListener(_handleAppStateChange);
    super.dispose();
  }
}
