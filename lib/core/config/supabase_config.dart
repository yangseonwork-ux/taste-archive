import 'package:flutter/foundation.dart';

abstract final class SupabaseConfig {
  static const url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://fnqhuivnuwmibrtagcwu.supabase.co',
  );

  // Publishable keys are designed for public clients. User data is protected
  // by authentication and Row Level Security, never by hiding this key.
  static const publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_rEuoOnSFBz8s3JYVeoNeYw_vrYzSCMd',
  );

  static const emailRedirectUrl = String.fromEnvironment(
    'SUPABASE_EMAIL_REDIRECT_URL',
    defaultValue: 'https://yangseonwork-ux.github.io/taste-archive/',
  );

  static String get resolvedAuthRedirectUrl {
    if (!kIsWeb) return emailRedirectUrl;
    return Uri.base.replace(query: null, fragment: null).toString();
  }
}
