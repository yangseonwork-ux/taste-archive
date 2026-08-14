import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/brand_mark.dart';
import '../../domain/models/user_data.dart';
import '../../state/app_scope.dart';
import '../../state/auth_scope.dart';
import '../../state/sync_scope.dart';
import '../auth/account_screen.dart';
import 'made_records_screen.dart';
import 'settings_screen.dart';
import 'taste_profile_screen.dart';
import 'want_to_make_screen.dart';

class MyPageScreen extends StatelessWidget {
  const MyPageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final auth = AuthScope.maybeOf(context);
    final sync = SyncScope.maybeOf(context);
    return CustomScrollView(
      slivers: [
        SliverSafeArea(
          bottom: false,
          sliver: SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 112),
            sliver: SliverList.list(children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(children: [
                  const BrandMark(size: 54),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('My Taste Archive',
                              style: AppTheme.english(
                                  size: 17, weight: FontWeight.w700)),
                          const SizedBox(height: 4),
                          Text(
                              '${state.tastes.length} tastes · ${state.madeRecords.length} made',
                              style: AppTheme.english(
                                  size: 12,
                                  weight: FontWeight.w500,
                                  color: AppColors.secondaryText)),
                        ]),
                  ),
                ]),
              ),
              const SizedBox(height: 20),
              if (auth != null && sync != null)
                _MenuTile(
                  icon: auth.isSignedIn
                      ? Icons.cloud_done_outlined
                      : Icons.cloud_outlined,
                  title: auth.isSignedIn ? 'Cloud Sync' : 'Account & Sync',
                  description: auth.isSignedIn
                      ? '${auth.account?.email ?? ''} · ${sync.statusLabel}'
                      : '계정을 연결해 여러 기기에서 기록 이어보기',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AccountScreen()),
                  ),
                ),
              _MenuTile(
                icon: Icons.auto_awesome_rounded,
                title: 'Your Taste',
                description: '기록을 통해 발견한 나의 맛 취향',
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const TasteProfileScreen())),
              ),
              _MenuTile(
                icon: Icons.bookmark_border_rounded,
                title: 'Want to Make',
                description: '${state.wantToMake.length}개의 만들어보고 싶은 음식',
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const WantToMakeScreen())),
              ),
              _MenuTile(
                icon: Icons.restaurant_menu_rounded,
                title: 'Made Records',
                description: '${state.madeRecords.length}개의 직접 만든 경험',
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const MadeRecordsScreen())),
              ),
              _MenuTile(
                icon: Icons.tune_rounded,
                title: 'Cooking Preferences',
                description:
                    '${state.preferences.cookingLevel.label} · ${state.preferences.preferredMaxCookingMinutes} min',
                onTap: () => _showPreferences(context),
              ),
              _MenuTile(
                icon: Icons.settings_outlined,
                title: 'Settings',
                description: '앱 사용 환경과 데이터 관리',
                onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SettingsScreen())),
              ),
            ]),
          ),
        ),
      ],
    );
  }

  void _showPreferences(BuildContext context) {
    final state = AppScope.of(context);
    var level = state.preferences.cookingLevel;
    var minutes = state.preferences.preferredMaxCookingMinutes.toDouble();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(builder: (context, setModalState) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
              20, 8, 20, MediaQuery.viewInsetsOf(context).bottom + 24),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Cooking Preferences',
                    style: AppTheme.english(size: 20, weight: FontWeight.w700)),
                const SizedBox(height: 18),
                DropdownButtonFormField<CookingLevel>(
                  value: level,
                  decoration: const InputDecoration(labelText: '요리 수준'),
                  items: CookingLevel.values
                      .map((value) => DropdownMenuItem(
                          value: value, child: Text(value.label)))
                      .toList(),
                  onChanged: (value) =>
                      setModalState(() => level = value ?? level),
                ),
                const SizedBox(height: 20),
                Text('편안한 최대 조리 시간: ${minutes.round()}분'),
                Slider(
                  value: minutes,
                  min: 15,
                  max: 90,
                  divisions: 5,
                  activeColor: AppColors.primary,
                  onChanged: (value) => setModalState(() => minutes = value),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () async {
                      final saved = await state.updatePreferences(
                        state.preferences.copyWith(
                          cookingLevel: level,
                          preferredMaxCookingMinutes: minutes.round(),
                        ),
                      );
                      if (!context.mounted) return;
                      if (saved) {
                        Navigator.pop(context);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              state.persistenceMessage ?? '설정을 저장하지 못했어요.',
                            ),
                          ),
                        );
                      }
                    },
                    child: const Text('저장'),
                  ),
                ),
              ]),
        );
      }),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile(
      {required this.icon,
      required this.title,
      required this.description,
      required this.onTap});
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
            side: const BorderSide(color: AppColors.border)),
        child: ListTile(
          onTap: onTap,
          minVerticalPadding: 15,
          leading: CircleAvatar(
            backgroundColor: const Color(0xFFF1D8D3),
            child: Icon(icon, color: AppColors.primary, size: 21),
          ),
          title: Text(title,
              style: AppTheme.english(size: 14, weight: FontWeight.w700)),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(description,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppColors.secondaryText)),
          ),
          trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
        ),
      ),
    );
  }
}
