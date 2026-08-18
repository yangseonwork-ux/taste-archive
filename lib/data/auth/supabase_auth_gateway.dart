import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/platform/oauth_redirect.dart';
import '../../domain/auth/auth_gateway.dart';

class SupabaseAuthGateway implements AuthGateway {
  SupabaseAuthGateway({
    required SupabaseClient client,
    required String emailRedirectUrl,
  })  : _client = client,
        _emailRedirectUrl = emailRedirectUrl;

  final SupabaseClient _client;
  final String _emailRedirectUrl;

  @override
  AuthAccount? get currentAccount => _mapUser(_client.auth.currentUser);

  @override
  Stream<AuthAccount?> get onAccountChanged => _client.auth.onAuthStateChange
      .map((state) => _mapUser(state.session?.user))
      .distinct((previous, next) => previous?.id == next?.id);

  @override
  Stream<void> get onPasswordRecovery => _client.auth.onAuthStateChange
      .where((state) => state.event == AuthChangeEvent.passwordRecovery)
      .map((_) {});

  @override
  Future<AuthAccount> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    final account = _mapUser(response.user);
    if (account == null) {
      throw const AuthException('로그인 세션을 만들지 못했어요.');
    }
    return account;
  }

  @override
  Future<AuthSignUpResult> signUp({
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signUp(
      email: email,
      password: password,
      emailRedirectTo: _emailRedirectUrl,
    );
    return AuthSignUpResult(
      account: _mapUser(response.user),
      needsEmailConfirmation: response.session == null,
    );
  }

  @override
  Future<void> signInWithGoogle() async {
    if (kIsWeb) {
      final response = await _client.auth.getOAuthSignInUrl(
        provider: OAuthProvider.google,
        redirectTo: _emailRedirectUrl,
        scopes: 'openid email profile',
      );
      redirectToOAuthUrl(response.url);
      return;
    }

    final launched = await _client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: _emailRedirectUrl,
      scopes: 'openid email profile',
    );
    if (!launched) {
      throw const AuthException('Google 로그인 화면을 열지 못했어요.');
    }
  }

  @override
  Future<void> requestPasswordReset(String email) {
    final redirectUri = Uri.parse(_emailRedirectUrl);
    final recoveryRedirect = redirectUri.replace(
      queryParameters: {
        ...redirectUri.queryParameters,
        'auth': 'recovery',
      },
      fragment: '',
    );
    return _client.auth.resetPasswordForEmail(
      email,
      redirectTo: recoveryRedirect.toString(),
    );
  }

  @override
  Future<void> updatePassword(String password) async {
    await _client.auth.updateUser(UserAttributes(password: password));
  }

  @override
  Future<void> signOut() => _client.auth.signOut();

  AuthAccount? _mapUser(User? user) {
    if (user == null) return null;
    return AuthAccount(id: user.id, email: user.email ?? '');
  }
}
