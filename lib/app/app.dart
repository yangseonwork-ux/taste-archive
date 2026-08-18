import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/brand_mark.dart';
import '../features/auth/password_recovery_screen.dart';
import '../features/auth/entry_login_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/shell/app_shell.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../state/auth_controller.dart';
import '../state/auth_scope.dart';
import '../state/entry_controller.dart';
import '../state/entry_scope.dart';
import '../state/home_greeting_controller.dart';
import '../state/home_greeting_scope.dart';
import '../state/sync_controller.dart';
import '../state/sync_scope.dart';

class TasteArchiveApp extends StatelessWidget {
  const TasteArchiveApp({
    super.key,
    required this.state,
    this.authController,
    this.syncController,
    this.entryController,
    this.homeGreetingController,
  });

  final AppState state;
  final AuthController? authController;
  final SyncController? syncController;
  final EntryController? entryController;
  final HomeGreetingController? homeGreetingController;

  @override
  Widget build(BuildContext context) {
    Widget child = MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Taste Archive',
      theme: AppTheme.light,
      home: const _AppGate(),
    );
    final sync = syncController;
    if (sync != null) {
      child = SyncScope(controller: sync, child: child);
    }
    final homeGreeting = homeGreetingController;
    if (homeGreeting != null) {
      child = HomeGreetingScope(controller: homeGreeting, child: child);
    }
    final entry = entryController;
    if (entry != null) {
      child = EntryScope(controller: entry, child: child);
    }
    final auth = authController;
    if (auth != null) {
      child = AuthScope(controller: auth, child: child);
    }
    return AppScope(
      state: state,
      child: child,
    );
  }
}

class _AppGate extends StatefulWidget {
  const _AppGate();

  @override
  State<_AppGate> createState() => _AppGateState();
}

class _AppGateState extends State<_AppGate> {
  Timer? _splashTimer;
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    _splashTimer = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) setState(() => _showSplash = false);
    });
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final auth = AuthScope.maybeOf(context);
    final entry = EntryScope.maybeOf(context);
    final sync = SyncScope.maybeOf(context);
    if (_showSplash || state.isLoading || (entry?.isLoading ?? false)) {
      return const _BrandSplashScreen();
    }
    if (auth?.needsPasswordUpdate ?? false) {
      return const PasswordRecoveryScreen();
    }
    if ((auth?.isSignedIn ?? false) &&
        sync != null &&
        !sync.initialSyncComplete) {
      return const _BrandSplashScreen();
    }
    if (auth != null &&
        !auth.isSignedIn &&
        entry != null &&
        !entry.guestAccessChosen) {
      return const EntryLoginScreen();
    }
    return state.onboardingComplete
        ? const AppShell()
        : const OnboardingScreen();
  }
}

class _BrandSplashScreen extends StatelessWidget {
  const _BrandSplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Semantics(
          label: 'Taste Archive를 시작하는 중',
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const BrandMark(size: 88),
              const SizedBox(height: 22),
              Text(
                'TASTE ARCHIVE',
                style: AppTheme.english(
                  size: 20,
                  weight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
