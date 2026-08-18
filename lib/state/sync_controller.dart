import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/models/taste_entry.dart';
import '../domain/models/user_data.dart';
import '../domain/repositories/taste_repository.dart';
import '../domain/sync/cloud_archive_store.dart';
import 'app_state.dart';
import 'auth_controller.dart';

enum ArchiveSyncStatus {
  signedOut,
  idle,
  syncing,
  synced,
  error,
}

class SyncController extends ChangeNotifier {
  SyncController({
    required AuthController authController,
    required AppState appState,
    required CloudArchiveStore cloudStore,
  })  : _authController = authController,
        _appState = appState,
        _cloudStore = cloudStore;

  final AuthController _authController;
  final AppState _appState;
  final CloudArchiveStore _cloudStore;

  ArchiveSyncStatus status = ArchiveSyncStatus.signedOut;
  DateTime? lastSyncedAt;
  String? message;
  bool initialSyncComplete = true;
  int _observedRevision = 0;
  String? _activeAccountId;
  bool _applyingCloudData = false;
  Timer? _debounce;

  bool get isSignedIn => _authController.isSignedIn;
  bool get isSyncing => status == ArchiveSyncStatus.syncing;

  String get statusLabel => switch (status) {
        ArchiveSyncStatus.signedOut => '기기에만 저장 중',
        ArchiveSyncStatus.idle => '동기화 대기 중',
        ArchiveSyncStatus.syncing => '클라우드와 동기화 중',
        ArchiveSyncStatus.synced => '모든 기록이 동기화됨',
        ArchiveSyncStatus.error => '동기화 재시도 필요',
      };

  void initialize() {
    _observedRevision = _appState.dataRevision;
    _authController.addListener(_handleAuthChange);
    _appState.addListener(_handleAppStateChange);
    _handleAuthChange();
  }

  void _handleAuthChange() {
    final accountId = _authController.account?.id;
    if (accountId == _activeAccountId) return;
    _activeAccountId = accountId;
    _debounce?.cancel();
    if (accountId == null) {
      initialSyncComplete = true;
      status = ArchiveSyncStatus.signedOut;
      message = null;
      notifyListeners();
      return;
    }
    initialSyncComplete = false;
    status = ArchiveSyncStatus.idle;
    notifyListeners();
    unawaited(syncNow(initialSignIn: true));
  }

  void _handleAppStateChange() {
    if (_appState.dataRevision == _observedRevision) return;
    _observedRevision = _appState.dataRevision;
    if (_applyingCloudData || !isSignedIn) return;
    status = ArchiveSyncStatus.idle;
    notifyListeners();
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 800),
      () => unawaited(syncNow()),
    );
  }

  Future<bool> syncNow({bool initialSignIn = false}) async {
    final userId = _authController.account?.id;
    if (userId == null) {
      status = ArchiveSyncStatus.signedOut;
      notifyListeners();
      return false;
    }
    if (isSyncing) return false;

    _debounce?.cancel();
    status = ArchiveSyncStatus.syncing;
    message = null;
    notifyListeners();

    try {
      var data = _appState.snapshot();
      final remote = await _cloudStore.load(userId);
      if (remote != null && initialSignIn) {
        data = _merge(data, remote.data);
        _applyingCloudData = true;
        final applied = await _appState.applySyncedData(data);
        _observedRevision = _appState.dataRevision;
        _applyingCloudData = false;
        if (!applied) {
          throw StateError(
            _appState.persistenceMessage ?? '동기화 데이터를 기기에 저장하지 못했어요.',
          );
        }
      }
      final saved = await _cloudStore.save(userId, data);
      _applyingCloudData = true;
      final applied = await _appState.applySyncedData(saved.data);
      _observedRevision = _appState.dataRevision;
      _applyingCloudData = false;
      if (!applied) {
        throw StateError(
          _appState.persistenceMessage ?? '동기화 데이터를 기기에 저장하지 못했어요.',
        );
      }
      lastSyncedAt = saved.updatedAt;
      status = ArchiveSyncStatus.synced;
      if (initialSignIn) initialSyncComplete = true;
      message = 'Taste Archive가 안전하게 동기화됐어요.';
      notifyListeners();
      return true;
    } catch (_) {
      _applyingCloudData = false;
      if (initialSignIn) initialSyncComplete = true;
      status = ArchiveSyncStatus.error;
      message = '기기에는 저장됐지만 클라우드 동기화에 실패했어요.';
      notifyListeners();
      return false;
    }
  }

  StoredUserData _merge(StoredUserData local, StoredUserData remote) {
    final tastes = <String, TasteEntry>{
      for (final item in local.tastes) item.id: item,
      for (final item in remote.tastes) item.id: item,
    }.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    final made = <String, MadeRecord>{
      for (final item in local.madeRecords) item.id: item,
      for (final item in remote.madeRecords) item.id: item,
    }.values.toList()
      ..sort((a, b) => b.madeAt.compareTo(a.madeAt));

    final wanted = <String, WantToMakeEntry>{};
    for (final item in [...local.wantToMake, ...remote.wantToMake]) {
      final current = wanted[item.recipeId];
      if (current == null || item.savedAt.isAfter(current.savedAt)) {
        wanted[item.recipeId] = item;
      }
    }

    return StoredUserData(
      tastes: tastes,
      wantToMake: wanted.values.toList()
        ..sort((a, b) => b.savedAt.compareTo(a.savedAt)),
      madeRecords: made,
      preferences: remote.preferences,
      onboardingComplete: local.onboardingComplete || remote.onboardingComplete,
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _authController.removeListener(_handleAuthChange);
    _appState.removeListener(_handleAppStateChange);
    super.dispose();
  }
}
