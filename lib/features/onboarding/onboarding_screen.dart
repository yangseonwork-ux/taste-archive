import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/brand_mark.dart';
import '../../core/widgets/taste_tag_chip.dart';
import '../../domain/models/taste_tag.dart';
import '../../domain/models/user_data.dart';
import '../../state/app_scope.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  final _selectedFlavorIds = <String>{};
  CookingLevel _level = CookingLevel.starting;
  int _page = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              child: Row(
                children: [
                  const BrandMark(size: 34),
                  const SizedBox(width: 11),
                  Text('TASTE ARCHIVE',
                      style:
                          AppTheme.english(size: 15, weight: FontWeight.w700)),
                  const Spacer(),
                  TextButton(
                    onPressed: _complete,
                    child: const Text('게스트로 계속하기'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (value) => setState(() => _page = value),
                children: [
                  _WelcomePage(onNext: _next),
                  _TastePreferencePage(
                    selected: _selectedFlavorIds,
                    onToggle: (id) => setState(() {
                      _selectedFlavorIds.contains(id)
                          ? _selectedFlavorIds.remove(id)
                          : _selectedFlavorIds.add(id);
                    }),
                  ),
                  _CookingLevelPage(
                    selected: _level,
                    onSelected: (value) => setState(() => _level = value),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 22),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      3,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: index == _page ? 24 : 7,
                        height: 7,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: index == _page
                              ? AppColors.primary
                              : AppColors.border,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _page == 2 ? _complete : _next,
                      child: Text(_page == 2 ? '나의 Taste Archive 시작하기' : '계속'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _next() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _complete() async {
    final saved = await AppScope.of(context).completeOnboarding(
      UserPreferences(
        cookingLevel: _level,
        preferredMaxCookingMinutes: 30,
        startingFlavorTagIds: _selectedFlavorIds.toList(),
      ),
    );
    if (!saved && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('설정을 저장하지 못했어요. 다시 시도해주세요.')),
      );
    }
  }
}

class _WelcomePage extends StatelessWidget {
  const _WelcomePage({required this.onNext});
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight - 48),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: constraints.maxHeight < 460 ? 210 : 270,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  image: const DecorationImage(
                    image: AssetImage('assets/images/lemon_ricotta_toast.png'),
                    fit: BoxFit.cover,
                  ),
                ),
                alignment: Alignment.bottomLeft,
                padding: const EdgeInsets.all(22),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(.94),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text('Collect what tasted good.',
                      style: AppTheme.english(size: 13)),
                ),
              ),
              const SizedBox(height: 34),
              Text('Discover your taste.',
                  style: AppTheme.english(size: 30, weight: FontWeight.w700)),
              const SizedBox(height: 9),
              Text(
                '좋았던 맛의 순간을 가볍게 모으고,\n내가 좋아하는 맛의 패턴을 발견해보세요.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.secondaryText,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TastePreferencePage extends StatelessWidget {
  const _TastePreferencePage({required this.selected, required this.onToggle});
  final Set<String> selected;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
      children: [
        Text('What tastes call to you?',
            style: AppTheme.english(size: 28, weight: FontWeight.w700)),
        const SizedBox(height: 8),
        Text(
          '평소 마음이 가는 맛을 골라주세요. 기록이 쌓이면 실제 취향으로 자연스럽게 바뀝니다.',
          style: Theme.of(context)
              .textTheme
              .bodyLarge
              ?.copyWith(color: AppColors.secondaryText),
        ),
        const SizedBox(height: 32),
        Wrap(
          spacing: 10,
          runSpacing: 12,
          children: TasteTags.flavors
              .map(
                (tag) => TasteTagChip(
                  tag: tag,
                  variant: TasteTagVariant.selectable,
                  selected: selected.contains(tag.id),
                  onTap: () => onToggle(tag.id),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class _CookingLevelPage extends StatelessWidget {
  const _CookingLevelPage({required this.selected, required this.onSelected});
  final CookingLevel selected;
  final ValueChanged<CookingLevel> onSelected;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
      children: [
        Text('How comfortable are you\nin the kitchen?',
            style: AppTheme.english(size: 27, weight: FontWeight.w700)),
        const SizedBox(height: 8),
        Text('요리를 하지 않아도 괜찮아요. 현재의 편안한 수준을 알려주세요.',
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(color: AppColors.secondaryText)),
        const SizedBox(height: 28),
        ...CookingLevel.values.map(
          (level) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _ChoiceCard(
              title: level.label,
              description: level.koreanDescription,
              selected: selected == level,
              onTap: () => onSelected(level),
            ),
          ),
        ),
      ],
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
  });
  final String title;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFFF1D8D3) : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 1.5 : 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: AppTheme.english(
                            size: 16, weight: FontWeight.w700)),
                    const SizedBox(height: 5),
                    Text(description,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppColors.secondaryText)),
                  ],
                ),
              ),
              Icon(
                  selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                  color: selected ? AppColors.primary : AppColors.border),
            ],
          ),
        ),
      ),
    );
  }
}
