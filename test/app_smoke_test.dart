import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:taste_archive/app/app.dart';
import 'package:taste_archive/data/repositories/mock_recipe_repository.dart';
import 'package:taste_archive/domain/auth/auth_gateway.dart';
import 'package:taste_archive/domain/repositories/entry_preference_store.dart';
import 'package:taste_archive/domain/repositories/taste_repository.dart';
import 'package:taste_archive/state/app_state.dart';
import 'package:taste_archive/state/auth_controller.dart';
import 'package:taste_archive/state/entry_controller.dart';

class _MemoryTasteRepository implements TasteRepository {
  StoredUserData? data;

  @override
  Future<TasteDataLoadResult> load() async => data == null
      ? const TasteDataLoadResult.missing()
      : TasteDataLoadResult.loaded(data!);

  @override
  Future<void> save(StoredUserData value) async => data = value;
}

class _MemoryEntryStore implements EntryPreferenceStore {
  bool? value;

  @override
  Future<bool?> loadGuestAccessChosen() async => value;

  @override
  Future<void> saveGuestAccessChosen(bool value) async {
    this.value = value;
  }
}

class _SignedOutAuthGateway implements AuthGateway {
  final _changes = StreamController<AuthAccount?>.broadcast();

  @override
  AuthAccount? get currentAccount => null;

  @override
  Stream<AuthAccount?> get onAccountChanged => _changes.stream;

  @override
  Stream<void> get onPasswordRecovery => const Stream.empty();

  @override
  Future<void> requestPasswordReset(String email) async {}

  @override
  Future<AuthAccount> signIn({
    required String email,
    required String password,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<void> signInWithGoogle() async {}

  @override
  Future<void> signOut() async {}

  @override
  Future<AuthSignUpResult> signUp({
    required String email,
    required String password,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<void> updatePassword(String password) async {}

  Future<void> close() => _changes.close();
}

void main() {
  testWidgets('onboarding can enter the main archive', (tester) async {
    final state = AppState(
      repository: _MemoryTasteRepository(),
      recipeRepository: const MockRecipeRepository(),
    );
    await state.initialize();

    await tester.pumpWidget(TasteArchiveApp(state: state));
    expect(find.text('TASTE ARCHIVE'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1400));
    await tester.pumpAndSettle();

    expect(find.text('Discover your taste.'), findsOneWidget);
    await tester.tap(find.text('건너뛰기'));
    await tester.pumpAndSettle();

    expect(find.text('TASTE ARCHIVE'), findsOneWidget);
    expect(find.text('홈'), findsOneWidget);
    expect(find.text('탐색'), findsOneWidget);
    expect(find.text('저장'), findsOneWidget);
    expect(find.text('마이페이지'), findsOneWidget);
  });

  testWidgets('a new signed-out user chooses guest before onboarding',
      (tester) async {
    final state = AppState(
      repository: _MemoryTasteRepository(),
      recipeRepository: const MockRecipeRepository(),
    );
    await state.initialize();
    final gateway = _SignedOutAuthGateway();
    final auth = AuthController(gateway: gateway)..initialize();
    final entry = EntryController(store: _MemoryEntryStore());
    await entry.initialize();

    await tester.pumpWidget(TasteArchiveApp(
      state: state,
      authController: auth,
      entryController: entry,
    ));
    await tester.pump(const Duration(milliseconds: 1400));
    await tester.pumpAndSettle();

    expect(find.text('Google로 계속하기'), findsOneWidget);
    expect(find.text('게스트로 둘러보기'), findsOneWidget);
    await tester.tap(find.text('게스트로 둘러보기'));
    await tester.pumpAndSettle();

    expect(find.text('Discover your taste.'), findsOneWidget);
    expect(find.text('건너뛰기'), findsOneWidget);
    await tester.tap(find.text('건너뛰기'));
    await tester.pumpAndSettle();

    expect(find.text('홈'), findsOneWidget);
    auth.dispose();
    await gateway.close();
  });
}
