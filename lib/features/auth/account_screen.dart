import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/brand_mark.dart';
import '../../state/auth_scope.dart';
import '../../state/entry_scope.dart';
import '../../state/sync_controller.dart';
import '../../state/sync_scope.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    return auth.isSignedIn ? const _SignedInAccountView() : const _AuthForm();
  }
}

class _AuthForm extends StatefulWidget {
  const _AuthForm();

  @override
  State<_AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<_AuthForm> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _createAccount = false;
  bool _hidePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
        children: [
          const Align(
              alignment: Alignment.centerLeft, child: BrandMark(size: 58)),
          const SizedBox(height: 22),
          Text(
            _createAccount ? 'Create your archive.' : 'Welcome back.',
            style: AppTheme.english(size: 29, weight: FontWeight.w800),
          ),
          const SizedBox(height: 7),
          Text(
            _createAccount
                ? '계정을 만들면 Taste 기록을 여러 기기에서 이어볼 수 있어요.'
                : '기기에 있는 기록과 클라우드 기록을 안전하게 연결해요.',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AppColors.secondaryText),
          ),
          const SizedBox(height: 30),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('로그인')),
              ButtonSegment(value: true, label: Text('계정 만들기')),
            ],
            selected: {_createAccount},
            onSelectionChanged: auth.isBusy
                ? null
                : (values) => setState(() => _createAccount = values.first),
          ),
          const SizedBox(height: 22),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(
              labelText: '이메일',
              hintText: 'you@example.com',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _passwordController,
            obscureText: _hidePassword,
            autofillHints: const [AutofillHints.password],
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: '비밀번호',
              helperText: _createAccount ? '6자 이상 입력해주세요.' : null,
              suffixIcon: IconButton(
                onPressed: () => setState(() => _hidePassword = !_hidePassword),
                icon: Icon(
                  _hidePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
          ),
          if (auth.message != null) ...[
            const SizedBox(height: 14),
            _MessageSurface(message: auth.message!),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: auth.isBusy ? null : _submit,
            child: Text(
              auth.isBusy
                  ? '연결 중…'
                  : (_createAccount ? '계정 만들기' : '로그인하고 동기화하기'),
            ),
          ),
          if (!_createAccount) ...[
            const SizedBox(height: 6),
            TextButton(
              onPressed: auth.isBusy ? null : _showPasswordResetDialog,
              child: const Text('비밀번호를 잊으셨나요?'),
            ),
          ],
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: auth.isBusy
                ? null
                : () async {
                    final continued =
                        await EntryScope.of(context).continueAsGuest();
                    if (continued && context.mounted) {
                      Navigator.of(context).pop();
                    }
                  },
            child: const Text('게스트로 계속하기'),
          ),
          const SizedBox(height: 8),
          Text(
            '기록은 이 기기에 저장되며, 나중에 계정과 연결할 수 있어요.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.secondaryText,
                ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (!email.contains('@') || password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('올바른 이메일과 6자 이상의 비밀번호를 입력해주세요.')),
      );
      return;
    }
    final auth = AuthScope.of(context);
    final success = _createAccount
        ? await auth.signUp(email: email, password: password)
        : await auth.signIn(email: email, password: password);
    if (!mounted) return;
    if (success && auth.isSignedIn) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _showPasswordResetDialog() async {
    final emailController = TextEditingController(
      text: _emailController.text.trim(),
    );
    final email = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('비밀번호 재설정'),
        content: TextField(
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          autofocus: true,
          decoration: const InputDecoration(
            labelText: '이메일',
            hintText: 'you@example.com',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(context).pop(emailController.text.trim()),
            child: const Text('재설정 링크 보내기'),
          ),
        ],
      ),
    );
    emailController.dispose();
    if (!mounted || email == null) return;
    if (!email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('올바른 이메일을 입력해주세요.')),
      );
      return;
    }
    await AuthScope.of(context).requestPasswordReset(email);
  }
}

class _SignedInAccountView extends StatelessWidget {
  const _SignedInAccountView();

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    final sync = SyncScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Account & Sync',
          style: AppTheme.english(size: 20, weight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BrandMark(size: 48),
                const SizedBox(height: 16),
                Text(
                  auth.account?.email ?? '',
                  style: AppTheme.english(size: 16, weight: FontWeight.w700),
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    Icon(
                      sync.status == ArchiveSyncStatus.error
                          ? Icons.cloud_off_outlined
                          : Icons.cloud_done_outlined,
                      size: 18,
                      color: sync.status == ArchiveSyncStatus.error
                          ? AppColors.primary
                          : AppColors.secondaryText,
                    ),
                    const SizedBox(width: 7),
                    Expanded(child: Text(sync.statusLabel)),
                  ],
                ),
                if (sync.message != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    sync.message!,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: sync.isSyncing ? null : sync.syncNow,
            icon: const Icon(Icons.sync_rounded),
            label: Text(sync.isSyncing ? '동기화 중…' : '지금 동기화'),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: auth.isBusy
                ? null
                : () async {
                    final success = await auth.signOut();
                    if (success && context.mounted) {
                      await EntryScope.maybeOf(context)?.requireAccessChoice();
                      if (context.mounted) Navigator.of(context).pop();
                    }
                  },
            child: const Text('로그아웃'),
          ),
          const SizedBox(height: 18),
          Text(
            '로그아웃해도 이 기기의 기록은 삭제되지 않습니다.',
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: AppColors.secondaryText),
          ),
        ],
      ),
    );
  }
}

class _MessageSurface extends StatelessWidget {
  const _MessageSurface({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.secondarySurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(message, style: Theme.of(context).textTheme.bodySmall),
    );
  }
}
