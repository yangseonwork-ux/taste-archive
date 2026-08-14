import 'package:flutter/material.dart';

import 'app/app.dart';
import 'data/repositories/local_taste_repository.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState(repository: LocalTasteRepository());
  await state.initialize();
  runApp(TasteArchiveApp(state: state));
}
