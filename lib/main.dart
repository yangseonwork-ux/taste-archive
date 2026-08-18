import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'core/config/supabase_config.dart';
import 'core/platform/recovery_redirect.dart';
import 'data/auth/supabase_auth_gateway.dart';
import 'data/repositories/local_taste_repository.dart';
import 'data/repositories/local_entry_preference_store.dart';
import 'data/repositories/local_home_greeting_history_store.dart';
import 'data/repositories/mock_recipe_repository.dart';
import 'data/repositories/supabase_cloud_archive_store.dart';
import 'state/app_state.dart';
import 'state/auth_controller.dart';
import 'state/entry_controller.dart';
import 'state/home_greeting_controller.dart';
import 'state/sync_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );
  final client = Supabase.instance.client;
  final state = AppState(
    repository: LocalTasteRepository(),
    recipeRepository: const MockRecipeRepository(),
  );
  await state.initialize();
  final entryController = EntryController(
    store: LocalEntryPreferenceStore(),
  );
  await entryController.initialize();
  final authController = AuthController(
    gateway: SupabaseAuthGateway(
      client: client,
      emailRedirectUrl: SupabaseConfig.resolvedAuthRedirectUrl,
    ),
    initialPasswordRecovery: isPasswordRecoveryRedirect,
  )..initialize();
  final syncController = SyncController(
    authController: authController,
    appState: state,
    cloudStore: SupabaseCloudArchiveStore(client: client),
  )..initialize();
  final homeGreetingController = HomeGreetingController(
    appState: state,
    historyStore: LocalHomeGreetingHistoryStore(),
  );
  await homeGreetingController.initialize();
  runApp(TasteArchiveApp(
    state: state,
    authController: authController,
    syncController: syncController,
    entryController: entryController,
    homeGreetingController: homeGreetingController,
  ));
}
