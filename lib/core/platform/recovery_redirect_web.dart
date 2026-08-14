// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

bool get isPasswordRecoveryRedirect =>
    Uri.base.queryParameters['auth'] == 'recovery';

void clearPasswordRecoveryRedirect() {
  final current = Uri.base;
  final query = Map<String, String>.of(current.queryParameters)..remove('auth');
  final clean = current.replace(
    queryParameters: query.isEmpty ? null : query,
    fragment: '',
  );
  html.window.history.replaceState(null, '', clean.toString());
}
