import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../state/auth_scope.dart';
import '../../state/sync_scope.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.maybeOf(context);
    final sync = SyncScope.maybeOf(context);
    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Settings',
              style: AppTheme.english(size: 20, weight: FontWeight.w700)),
          Text('앱 사용 환경과 데이터 안내', style: Theme.of(context).textTheme.bodySmall),
        ]),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          const _InfoTile(
            icon: Icons.phone_iphone_rounded,
            title: 'Local Data',
            description: '기록은 먼저 이 기기에 저장되어 오프라인에서도 사용할 수 있습니다.',
          ),
          const SizedBox(height: 12),
          _InfoTile(
            icon: Icons.cloud_outlined,
            title: 'Sync',
            description: auth?.isSignedIn == true
                ? sync?.statusLabel ?? '클라우드 연결됨'
                : '계정을 연결하면 기록과 사진을 비공개 클라우드에 백업합니다.',
          ),
          const SizedBox(height: 12),
          const _InfoTile(
            icon: Icons.info_outline_rounded,
            title: 'Taste Archive V1',
            description: '좋았던 맛을 모으며 나의 취향을 발견하는 개인적인 Taste Journal.',
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: AppColors.primary),
        const SizedBox(width: 14),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style: AppTheme.english(size: 14, weight: FontWeight.w700)),
            const SizedBox(height: 5),
            Text(description, style: Theme.of(context).textTheme.bodySmall),
          ]),
        ),
      ]),
    );
  }
}
