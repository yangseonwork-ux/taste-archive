import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/brand_mark.dart';
import '../../core/platform/recovery_redirect.dart';
import '../../state/auth_scope.dart';

class PasswordRecoveryScreen extends StatefulWidget {
  const PasswordRecoveryScreen({super.key});

  @override
  State<PasswordRecoveryScreen> createState() => _PasswordRecoveryScreenState();
}

class _PasswordRecoveryScreenState extends State<PasswordRecoveryScreen> {
  final _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();
  bool _hidePassword = true;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 40),
          children: [
            const Align(
              alignment: Alignment.centerLeft,
              child: BrandMark(size: 58),
            ),
            const SizedBox(height: 24),
            Text(
              'Set a new password.',
              style: AppTheme.english(size: 29, weight: FontWeight.w800),
            ),
            const SizedBox(height: 7),
            Text(
              'Taste Archive 계정에서 사용할 새 비밀번호를 입력해주세요.',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.secondaryText),
            ),
            const SizedBox(height: 28),
            TextField(
              controller: _passwordController,
              obscureText: _hidePassword,
              autofillHints: const [AutofillHints.newPassword],
              decoration: InputDecoration(
                labelText: '새 비밀번호',
                helperText: '6자 이상 입력해주세요.',
                suffixIcon: IconButton(
                  onPressed: () =>
                      setState(() => _hidePassword = !_hidePassword),
                  icon: Icon(
                    _hidePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _confirmationController,
              obscureText: _hidePassword,
              autofillHints: const [AutofillHints.newPassword],
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(labelText: '새 비밀번호 확인'),
            ),
            if (auth.message != null) ...[
              const SizedBox(height: 14),
              Text(
                auth.message!,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppColors.secondaryText),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: auth.isBusy ? null : _submit,
              child: Text(auth.isBusy ? '저장 중…' : '새 비밀번호 저장'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final password = _passwordController.text;
    if (password.length < 6 || password != _confirmationController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('6자 이상의 동일한 비밀번호를 입력해주세요.')),
      );
      return;
    }
    final success = await AuthScope.of(context).updatePassword(password);
    if (success) {
      clearPasswordRecoveryRedirect();
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('새 비밀번호를 저장하지 못했어요. 다시 시도해주세요.')),
    );
  }
}
