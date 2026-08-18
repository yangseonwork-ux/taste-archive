import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:taste_archive/data/repositories/mock_recipe_repository.dart';
import 'package:taste_archive/domain/auth/auth_gateway.dart';
import 'package:taste_archive/domain/models/taste_entry.dart';
import 'package:taste_archive/domain/models/user_data.dart';
import 'package:taste_archive/domain/repositories/taste_repository.dart';
import 'package:taste_archive/domain/sync/cloud_archive_store.dart';
import 'package:taste_archive/state/app_state.dart';
import 'package:taste_archive/state/auth_controller.dart';
import 'package:taste_archive/state/sync_controller.dart';

const _preferences = UserPreferences(
  cookingLevel: CookingLevel.starting,
  preferredMaxCookingMinutes: 30,
  startingFlavorTagIds: [],
);

StoredUserData _data({
  List<TasteEntry> tastes = const [],
  UserPreferences preferences = _preferences,
}) {
  return StoredUserData(
    tastes: tastes,
    wantToMake: const [],
    madeRecords: const [],
    preferences: preferences,
    onboardingComplete: true,
  );
}

TasteEntry _taste(String id, DateTime createdAt) {
  return TasteEntry(
    id: id,
    name: 'Taste $id',
    imagePath: 'assets/images/taste_1.jpg',
    category: TasteCategory.food,
    flavorTagIds: const ['fresh'],
    textureTagIds: const ['crispy'],
    source: 'Test',
    memo: '',
    loved: false,
    rating: 4,
    experienceDate: TasteExperienceDate.fromLocalDateTime(createdAt),
    createdAt: createdAt,
  );
}

class _MemoryTasteRepository implements TasteRepository {
  _MemoryTasteRepository(this.data);

  StoredUserData data;

  @override
  Future<TasteDataLoadResult> load() async => TasteDataLoadResult.loaded(data);

  @override
  Future<void> save(StoredUserData value) async {
    data = value;
  }
}

class _FakeAuthGateway implements AuthGateway {
  _FakeAuthGateway({this.account});

  final _changes = StreamController<AuthAccount?>.broadcast(sync: true);
  AuthAccount? account;

  @override
  AuthAccount? get currentAccount => account;

  @override
  Stream<AuthAccount?> get onAccountChanged => _changes.stream;

  @override
  Stream<void> get onPasswordRecovery => const Stream.empty();

  @override
  Future<AuthAccount> signIn({
    required String email,
    required String password,
  }) async {
    account = AuthAccount(id: 'user-1', email: email);
    _changes.add(account);
    return account!;
  }

  @override
  Future<AuthSignUpResult> signUp({
    required String email,
    required String password,
  }) async {
    final created = AuthAccount(id: 'user-1', email: email);
    account = created;
    _changes.add(account);
    return AuthSignUpResult(account: created, needsEmailConfirmation: false);
  }

  @override
  Future<void> requestPasswordReset(String email) async {}

  @override
  Future<void> updatePassword(String password) async {}

  @override
  Future<void> signInWithGoogle() async {}

  @override
  Future<void> signOut() async {
    account = null;
    _changes.add(null);
  }

  Future<void> close() => _changes.close();
}

class _FakeCloudArchiveStore implements CloudArchiveStore {
  _FakeCloudArchiveStore({this.remote});

  CloudArchiveSnapshot? remote;
  int loadCalls = 0;
  int saveCalls = 0;

  @override
  Future<CloudArchiveSnapshot?> load(String userId) async {
    loadCalls++;
    return remote;
  }

  @override
  Future<CloudArchiveSnapshot> save(
    String userId,
    StoredUserData data,
  ) async {
    saveCalls++;
    remote = CloudArchiveSnapshot(data: data, updatedAt: DateTime.now());
    return remote!;
  }
}

Future<void> _waitUntil(bool Function() predicate) async {
  final deadline = DateTime.now().add(const Duration(seconds: 3));
  while (!predicate()) {
    if (DateTime.now().isAfter(deadline)) {
      fail('Timed out while waiting for the sync controller.');
    }
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

Future<({AppState appState, AuthController auth, SyncController sync})>
    _harness({
  required StoredUserData local,
  required _FakeAuthGateway gateway,
  required _FakeCloudArchiveStore cloud,
}) async {
  final appState = AppState(
    repository: _MemoryTasteRepository(local),
    recipeRepository: const MockRecipeRepository(),
  );
  await appState.initialize();
  final auth = AuthController(gateway: gateway)..initialize();
  final sync = SyncController(
    authController: auth,
    appState: appState,
    cloudStore: cloud,
  )..initialize();
  return (appState: appState, auth: auth, sync: sync);
}

void main() {
  test('keeps local changes offline while signed out', () async {
    final gateway = _FakeAuthGateway();
    final cloud = _FakeCloudArchiveStore();
    final harness = await _harness(
      local: _data(),
      gateway: gateway,
      cloud: cloud,
    );

    await harness.appState.addTaste(_taste('local', DateTime(2026, 1, 1)));
    await Future<void>.delayed(const Duration(milliseconds: 900));

    expect(cloud.saveCalls, 0);
    expect(harness.sync.status, ArchiveSyncStatus.signedOut);

    harness.sync.dispose();
    harness.auth.dispose();
    await gateway.close();
  });

  test('merges local and remote archives on the first signed-in sync',
      () async {
    final gateway = _FakeAuthGateway(
      account: const AuthAccount(id: 'user-1', email: 'taste@example.com'),
    );
    const remotePreferences = UserPreferences(
      cookingLevel: CookingLevel.confident,
      preferredMaxCookingMinutes: 60,
      startingFlavorTagIds: ['tangy'],
    );
    final cloud = _FakeCloudArchiveStore(
      remote: CloudArchiveSnapshot(
        data: _data(
          tastes: [_taste('remote', DateTime(2026, 1, 2))],
          preferences: remotePreferences,
        ),
        updatedAt: DateTime(2026, 1, 2),
      ),
    );
    final harness = await _harness(
      local: _data(tastes: [_taste('local', DateTime(2026, 1, 1))]),
      gateway: gateway,
      cloud: cloud,
    );

    await _waitUntil(() => harness.sync.status == ArchiveSyncStatus.synced);

    expect(harness.appState.tastes.map((item) => item.id), [
      'remote',
      'local',
    ]);
    expect(harness.appState.preferences.cookingLevel, CookingLevel.confident);
    expect(cloud.saveCalls, 1);

    harness.sync.dispose();
    harness.auth.dispose();
    await gateway.close();
  });

  test('uploads a later local mutation after the debounce window', () async {
    final gateway = _FakeAuthGateway(
      account: const AuthAccount(id: 'user-1', email: 'taste@example.com'),
    );
    final cloud = _FakeCloudArchiveStore();
    final harness = await _harness(
      local: _data(),
      gateway: gateway,
      cloud: cloud,
    );
    await _waitUntil(() => harness.sync.status == ArchiveSyncStatus.synced);
    final initialSaves = cloud.saveCalls;

    await harness.appState.addTaste(_taste('new', DateTime(2026, 1, 3)));
    await _waitUntil(() => cloud.saveCalls > initialSaves);

    expect(cloud.remote?.data.tastes.single.id, 'new');
    expect(harness.sync.status, ArchiveSyncStatus.synced);

    harness.sync.dispose();
    harness.auth.dispose();
    await gateway.close();
  });
}
