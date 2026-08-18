import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:taste_archive/domain/auth/auth_gateway.dart';
import 'package:taste_archive/state/auth_controller.dart';

class _FakeAuthGateway implements AuthGateway {
  final _changes = StreamController<AuthAccount?>.broadcast(sync: true);
  final _recoveryChanges = StreamController<void>.broadcast(sync: true);

  AuthAccount? account;
  Object? signInError;
  bool confirmationRequired = false;
  String? resetEmail;
  String? updatedPassword;
  bool googleSignInStarted = false;

  @override
  AuthAccount? get currentAccount => account;

  @override
  Stream<AuthAccount?> get onAccountChanged => _changes.stream;

  @override
  Stream<void> get onPasswordRecovery => _recoveryChanges.stream;

  @override
  Future<AuthAccount> signIn({
    required String email,
    required String password,
  }) async {
    if (signInError case final error?) throw error;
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
    if (!confirmationRequired) {
      account = created;
      _changes.add(account);
    }
    return AuthSignUpResult(
      account: created,
      needsEmailConfirmation: confirmationRequired,
    );
  }

  @override
  Future<void> requestPasswordReset(String email) async {
    resetEmail = email;
  }

  @override
  Future<void> updatePassword(String password) async {
    updatedPassword = password;
  }

  @override
  Future<void> signInWithGoogle() async {
    googleSignInStarted = true;
  }

  void emitPasswordRecovery() => _recoveryChanges.add(null);

  @override
  Future<void> signOut() async {
    account = null;
    _changes.add(null);
  }

  Future<void> close() async {
    await _changes.close();
    await _recoveryChanges.close();
  }
}

void main() {
  test('signs in and exposes the current account', () async {
    final gateway = _FakeAuthGateway();
    final controller = AuthController(gateway: gateway)..initialize();

    final success = await controller.signIn(
      email: 'taste@example.com',
      password: 'password',
    );

    expect(success, isTrue);
    expect(controller.account?.id, 'user-1');
    expect(controller.isSignedIn, isTrue);
    expect(controller.message, contains('연결'));

    controller.dispose();
    await gateway.close();
  });

  test('keeps the user signed out until email confirmation is complete',
      () async {
    final gateway = _FakeAuthGateway()..confirmationRequired = true;
    final controller = AuthController(gateway: gateway)..initialize();

    final success = await controller.signUp(
      email: 'taste@example.com',
      password: 'password',
    );

    expect(success, isTrue);
    expect(controller.isSignedIn, isFalse);
    expect(controller.message, contains('확인 이메일'));

    controller.dispose();
    await gateway.close();
  });

  test('turns authentication failures into a user-facing message', () async {
    final gateway = _FakeAuthGateway()
      ..signInError = Exception('Invalid login credentials');
    final controller = AuthController(gateway: gateway)..initialize();

    final success = await controller.signIn(
      email: 'taste@example.com',
      password: 'wrong-password',
    );

    expect(success, isFalse);
    expect(controller.isSignedIn, isFalse);
    expect(controller.message, '이메일 또는 비밀번호가 맞지 않아요.');

    controller.dispose();
    await gateway.close();
  });

  test('starts the Google OAuth flow through the auth gateway', () async {
    final gateway = _FakeAuthGateway();
    final controller = AuthController(gateway: gateway)..initialize();

    expect(await controller.signInWithGoogle(), isTrue);
    expect(gateway.googleSignInStarted, isTrue);
    expect(controller.message, contains('Google'));

    controller.dispose();
    await gateway.close();
  });

  test('requests recovery and updates the password after the recovery event',
      () async {
    final gateway = _FakeAuthGateway();
    final controller = AuthController(gateway: gateway)..initialize();

    expect(
      await controller.requestPasswordReset('taste@example.com'),
      isTrue,
    );
    expect(gateway.resetEmail, 'taste@example.com');
    expect(controller.message, contains('재설정 링크'));

    gateway.emitPasswordRecovery();
    expect(controller.needsPasswordUpdate, isTrue);

    expect(await controller.updatePassword('new-password'), isTrue);
    expect(gateway.updatedPassword, 'new-password');
    expect(controller.needsPasswordUpdate, isFalse);

    controller.dispose();
    await gateway.close();
  });

  test('restores the recovery screen when the callback reloads the app',
      () async {
    final gateway = _FakeAuthGateway()
      ..account = const AuthAccount(
        id: 'user-1',
        email: 'taste@example.com',
      );
    final controller = AuthController(
      gateway: gateway,
      initialPasswordRecovery: true,
    )..initialize();

    expect(controller.isSignedIn, isTrue);
    expect(controller.needsPasswordUpdate, isTrue);

    controller.dispose();
    await gateway.close();
  });
}
