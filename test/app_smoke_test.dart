import 'package:flutter_test/flutter_test.dart';
import 'package:taste_archive/app/app.dart';
import 'package:taste_archive/data/repositories/mock_recipe_repository.dart';
import 'package:taste_archive/domain/repositories/taste_repository.dart';
import 'package:taste_archive/state/app_state.dart';

class _MemoryTasteRepository implements TasteRepository {
  StoredUserData? data;

  @override
  Future<TasteDataLoadResult> load() async => data == null
      ? const TasteDataLoadResult.missing()
      : TasteDataLoadResult.loaded(data!);

  @override
  Future<void> save(StoredUserData value) async => data = value;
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
    await tester.tap(find.text('게스트로 계속하기'));
    await tester.pumpAndSettle();

    expect(find.text('TASTE ARCHIVE'), findsOneWidget);
    expect(find.text('홈'), findsOneWidget);
    expect(find.text('탐색'), findsOneWidget);
    expect(find.text('저장'), findsOneWidget);
    expect(find.text('마이페이지'), findsOneWidget);
  });
}
