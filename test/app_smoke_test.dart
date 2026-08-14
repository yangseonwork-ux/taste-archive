import 'package:flutter_test/flutter_test.dart';
import 'package:taste_archive/app/app.dart';
import 'package:taste_archive/domain/repositories/taste_repository.dart';
import 'package:taste_archive/state/app_state.dart';

class _MemoryTasteRepository implements TasteRepository {
  StoredUserData? data;

  @override
  Future<StoredUserData?> load() async => data;

  @override
  Future<void> save(StoredUserData value) async => data = value;
}

void main() {
  testWidgets('onboarding can enter the main archive', (tester) async {
    final state = AppState(repository: _MemoryTasteRepository());
    await state.initialize();

    await tester.pumpWidget(TasteArchiveApp(state: state));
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
}
