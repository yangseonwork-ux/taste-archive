import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/services/local_image_store.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/asset_or_file_image.dart';
import '../../domain/models/recipe.dart';
import '../../state/app_scope.dart';

class MadeItScreen extends StatefulWidget {
  const MadeItScreen({super.key, required this.recipe});
  final Recipe recipe;

  @override
  State<MadeItScreen> createState() => _MadeItScreenState();
}

class _MadeItScreenState extends State<MadeItScreen> {
  final _memoController = TextEditingController();
  double _rating = 4;
  bool _again = true;
  bool _saving = false;
  String _imagePath = '';

  @override
  void dispose() {
    _memoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Made It',
              style: AppTheme.english(size: 20, weight: FontWeight.w700)),
          Text('만들어본 경험을 남겨요', style: Theme.of(context).textTheme.bodySmall),
        ]),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Material(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(22),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: _pickImage,
              child: AspectRatio(
                aspectRatio: 1.5,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AssetOrFileImage(
                      path: _imagePath.isEmpty
                          ? widget.recipe.imagePath
                          : _imagePath,
                    ),
                    Positioned(
                      right: 12,
                      bottom: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(.94),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.add_a_photo_outlined, size: 18),
                            const SizedBox(width: 6),
                            Text(_imagePath.isEmpty ? '내 사진 추가' : '사진 변경'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(widget.recipe.name,
              style: AppTheme.english(size: 22, weight: FontWeight.w700)),
          const SizedBox(height: 22),
          Text('얼마나 만족스러웠나요?', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          Row(
            children: List.generate(
              5,
              (index) => IconButton(
                onPressed: () => setState(() => _rating = index + 1),
                tooltip: '${index + 1}점',
                icon: Icon(
                  index < _rating
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,
                  color: const Color(0xFFE3B35A),
                  size: 32,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _memoController,
            minLines: 3,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: '어땠나요?',
              hintText: '다음번에 바꾸고 싶은 점도 함께 남겨보세요',
            ),
          ),
          const SizedBox(height: 12),
          SwitchListTile.adaptive(
            value: _again,
            onChanged: (value) => setState(() => _again = value),
            activeColor: AppColors.primary,
            tileColor: AppColors.surface,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: AppColors.border)),
            title: const Text('다시 만들고 싶어요'),
            subtitle: const Text('이 선택은 Taste Profile에 반영됩니다'),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? '기록 중…' : 'Made 기록 남기기'),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final state = AppScope.of(context);
    final saved = await state.addMadeRecord(
      recipe: widget.recipe,
      rating: _rating,
      memo: _memoController.text.trim(),
      wouldMakeAgain: _again,
      imagePath: _imagePath,
    );
    if (!mounted) return;
    if (saved) {
      final navigator = Navigator.of(context);
      final messenger = ScaffoldMessenger.of(context);
      navigator
        ..pop()
        ..pop();
      messenger.showSnackBar(
          const SnackBar(content: Text('만들어본 맛이 Taste Profile에 반영됐어요.')));
    } else {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.persistenceMessage ?? '기록을 저장하지 못했어요.')),
      );
    }
  }

  Future<void> _pickImage() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 88,
      maxWidth: 1800,
    );
    if (image == null) return;
    try {
      final savedPath = await LocalImageStore.persist(image);
      if (mounted) setState(() => _imagePath = savedPath);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('사진을 저장하지 못했어요. 다시 시도해주세요.')),
      );
    }
  }
}
