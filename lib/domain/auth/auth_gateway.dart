class AuthAccount {
  const AuthAccount({required this.id, required this.email});

  final String id;
  final String email;
}

class AuthSignUpResult {
  const AuthSignUpResult({
    required this.account,
    required this.needsEmailConfirmation,
  });

  final AuthAccount? account;
  final bool needsEmailConfirmation;
}

abstract interface class AuthGateway {
  AuthAccount? get currentAccount;
  Stream<AuthAccount?> get onAccountChanged;
  Stream<void> get onPasswordRecovery;

  Future<AuthAccount> signIn({
    required String email,
    required String password,
  });

  Future<AuthSignUpResult> signUp({
    required String email,
    required String password,
  });

  Future<void> signInWithGoogle();

  Future<void> requestPasswordReset(String email);

  Future<void> updatePassword(String password);

  Future<void> signOut();
}
