import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/auth/auth_gateway.dart';

class AuthController extends ChangeNotifier {
  AuthController({
    required AuthGateway gateway,
    bool initialPasswordRecovery = false,
  })  : _gateway = gateway,
        needsPasswordUpdate = initialPasswordRecovery;

  final AuthGateway _gateway;
  StreamSubscription<AuthAccount?>? _subscription;
  StreamSubscription<void>? _passwordRecoverySubscription;

  AuthAccount? account;
  bool isBusy = false;
  bool needsPasswordUpdate = false;
  String? message;

  bool get isSignedIn => account != null;

  void initialize() {
    account = _gateway.currentAccount;
    if (account == null) needsPasswordUpdate = false;
    _subscription = _gateway.onAccountChanged.listen((value) {
      account = value;
      notifyListeners();
    });
    _passwordRecoverySubscription = _gateway.onPasswordRecovery.listen((_) {
      needsPasswordUpdate = true;
      message = '새 비밀번호를 설정해주세요.';
      notifyListeners();
    });
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    return _run(() async {
      account = await _gateway.signIn(email: email, password: password);
      message = 'Taste Archive가 계정과 연결됐어요.';
    });
  }

  Future<bool> signUp({
    required String email,
    required String password,
  }) async {
    return _run(() async {
      final result = await _gateway.signUp(email: email, password: password);
      account = result.needsEmailConfirmation ? account : result.account;
      message = result.needsEmailConfirmation
          ? '확인 이메일을 보냈어요. 이메일 인증 후 로그인해주세요.'
          : '계정을 만들고 Taste Archive를 연결했어요.';
    });
  }

  Future<bool> signInWithGoogle() {
    return _run(() async {
      await _gateway.signInWithGoogle();
      message = 'Google 로그인 화면으로 이동하고 있어요.';
    });
  }

  Future<bool> signOut() async {
    return _run(() async {
      await _gateway.signOut();
      account = null;
      message = '이 기기의 기록은 유지되고 클라우드 연결만 해제됐어요.';
    });
  }

  Future<bool> requestPasswordReset(String email) {
    return _run(() async {
      await _gateway.requestPasswordReset(email);
      message = '가입된 이메일이라면 비밀번호 재설정 링크를 보내드렸어요.';
    });
  }

  Future<bool> updatePassword(String password) {
    return _run(() async {
      await _gateway.updatePassword(password);
      needsPasswordUpdate = false;
      message = '새 비밀번호가 저장됐어요.';
    });
  }

  Future<bool> _run(Future<void> Function() action) async {
    isBusy = true;
    message = null;
    notifyListeners();
    try {
      await action();
      return true;
    } catch (error) {
      message = _friendlyMessage(error);
      return false;
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  String _friendlyMessage(Object error) {
    final raw = error.toString().replaceFirst('AuthException(message: ', '');
    if (raw.contains('Invalid login credentials')) {
      return '이메일 또는 비밀번호가 맞지 않아요.';
    }
    if (raw.contains('Email not confirmed')) {
      return '이메일 인증을 먼저 완료해주세요.';
    }
    if (raw.contains('User already registered')) {
      return '이미 가입된 이메일이에요. 로그인해주세요.';
    }
    if (raw.contains('Password should be at least')) {
      return '비밀번호는 6자 이상으로 입력해주세요.';
    }
    if (raw.contains('provider is not enabled') ||
        raw.contains('Unsupported provider')) {
      return 'Google 로그인이 아직 설정되지 않았어요.';
    }
    return '계정 연결 중 문제가 생겼어요. 잠시 후 다시 시도해주세요.';
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _passwordRecoverySubscription?.cancel();
    super.dispose();
  }
}
