import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/services/local_image_store.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/id_generator.dart';
import '../../core/widgets/asset_or_file_image.dart';
import '../../core/widgets/section_heading.dart';
import '../../core/widgets/taste_tag_chip.dart';
import '../../domain/models/taste_entry.dart';
import '../../domain/models/taste_tag.dart';
import '../../state/app_scope.dart';

class AddTasteScreen extends StatefulWidget {
  const AddTasteScreen({super.key, this.initialEntry});

  final TasteEntry? initialEntry;

  @override
  State<AddTasteScreen> createState() => _AddTasteScreenState();
}

class _AddTasteScreenState extends State<AddTasteScreen> {
  final _nameController = TextEditingController();
  final _sourceController = TextEditingController();
  final _memoController = TextEditingController();
  final _flavors = <String>{};
  final _textures = <String>{};
  TasteCategory _category = TasteCategory.food;
  late TasteExperienceDate _experienceDate;
  String _imagePath = '';
  bool _loved = false;
  bool _saving = false;

  bool get _editing => widget.initialEntry != null;

  @override
  void initState() {
    super.initState();
    final entry = widget.initialEntry;
    _experienceDate = entry?.experienceDate ??
        TasteExperienceDate.fromLocalDateTime(DateTime.now());
    if (entry == null) return;
    _nameController.text = entry.name;
    _sourceController.text = entry.source;
    _memoController.text = entry.memo;
    _flavors.addAll(entry.flavorTagIds);
    _textures.addAll(entry.textureTagIds);
    _category = entry.category;
    _imagePath = entry.imagePath;
    _loved = entry.loved;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _sourceController.dispose();
    _memoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_editing ? 'Edit Taste' : 'Add a Taste',
                style: AppTheme.english(size: 20, weight: FontWeight.w700)),
            Text(_editing ? '기록한 맛의 순간을 다듬어요' : '좋았던 맛의 순간을 기록해요',
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
        children: [
          _PhotoPicker(imagePath: _imagePath, onTap: _pickImage),
          const SizedBox(height: 18),
          TextField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
                labelText: '음식 이름', hintText: '예: Lemon Ricotta Toast'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<TasteCategory>(
            value: _category,
            decoration: const InputDecoration(labelText: '카테고리'),
            items: TasteCategory.values
                .map((item) => DropdownMenuItem(
                    value: item,
                    child: Text('${item.label} · ${item.koreanLabel}')))
                .toList(),
            onChanged: (value) =>
                setState(() => _category = value ?? _category),
          ),
          const SizedBox(height: 12),
          _ExperienceDateField(
            value: _experienceDate,
            onTap: _selectExperienceDate,
          ),
          const SizedBox(height: 28),
          const SectionHeading(title: 'Flavor', description: '어떤 맛이 특히 좋았나요?'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 9,
            runSpacing: 10,
            children: TasteTags.flavors
                .map(
                  (tag) => TasteTagChip(
                    tag: tag,
                    variant: TasteTagVariant.selectable,
                    selected: _flavors.contains(tag.id),
                    onTap: () => setState(() => _toggle(_flavors, tag.id)),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 28),
          const SectionHeading(
              title: 'Texture', description: '기억에 남은 식감을 골라주세요'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 9,
            runSpacing: 10,
            children: TasteTags.textures
                .map(
                  (tag) => TasteTagChip(
                    tag: tag,
                    variant: TasteTagVariant.texture,
                    selected: _textures.contains(tag.id),
                    onTap: () => setState(() => _toggle(_textures, tag.id)),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 28),
          TextField(
            controller: _sourceController,
            decoration: const InputDecoration(
                labelText: '어디에서 발견했나요?', hintText: '카페, 여행, 친구 추천 등'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _memoController,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: '한 줄 메모',
              hintText: '왜 이 맛이 좋았는지 가볍게 남겨보세요',
            ),
          ),
          const SizedBox(height: 12),
          SwitchListTile.adaptive(
            value: _loved,
            onChanged: (value) => setState(() => _loved = value),
            activeColor: AppColors.primary,
            tileColor: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: AppColors.border),
            ),
            title: const Text('Loved'),
            subtitle: const Text('특히 좋았던 맛으로 표시할게요'),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(
                _saving ? '저장 중…' : (_editing ? '수정 내용 저장하기' : '이 맛을 간직하기')),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage() async {
    final image = await ImagePicker().pickImage(
        source: ImageSource.gallery, imageQuality: 88, maxWidth: 1800);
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

  void _toggle(Set<String> values, String id) {
    values.contains(id) ? values.remove(id) : values.add(id);
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('음식 이름을 입력해주세요.')));
      return;
    }
    setState(() => _saving = true);
    final now = DateTime.now();
    final initial = widget.initialEntry;
    final entry = TasteEntry(
      id: initial?.id ?? IdGenerator.create('taste'),
      name: name,
      imagePath: _imagePath.isEmpty
          ? 'assets/images/lemon_ricotta_toast.png'
          : _imagePath,
      category: _category,
      flavorTagIds: _flavors.toList(),
      textureTagIds: _textures.toList(),
      source: _sourceController.text.trim(),
      memo: _memoController.text.trim(),
      loved: _loved,
      rating: initial?.rating,
      experienceDate: _experienceDate,
      createdAt: initial?.createdAt ?? now,
      recipeId: initial?.recipeId,
      madeRecordId: initial?.madeRecordId,
    );
    final state = AppScope.of(context);
    final saved =
        _editing ? await state.updateTaste(entry) : await state.addTaste(entry);
    if (!mounted) return;
    if (saved) {
      Navigator.of(context).pop();
    } else {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.persistenceMessage ?? '저장하지 못했어요.')),
      );
    }
  }

  Future<void> _selectExperienceDate() async {
    final selected = await showModalBottomSheet<TasteExperienceDate>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ExperienceDateSheet(initialValue: _experienceDate),
    );
    if (selected != null && mounted) {
      setState(() => _experienceDate = selected);
    }
  }
}

class _ExperienceDateField extends StatelessWidget {
  const _ExperienceDateField({required this.value, required this.onTap});

  final TasteExperienceDate value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(
            children: [
              const Icon(Icons.calendar_today_outlined,
                  size: 20, color: AppColors.primary),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('When was this?',
                        style: AppTheme.english(
                            size: 14, weight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text('맛을 경험한 시점 · ${value.koreanLabel}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.secondaryText,
                            )),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.secondaryText),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExperienceDateSheet extends StatefulWidget {
  const _ExperienceDateSheet({required this.initialValue});

  final TasteExperienceDate initialValue;

  @override
  State<_ExperienceDateSheet> createState() => _ExperienceDateSheetState();
}

class _ExperienceDateSheetState extends State<_ExperienceDateSheet> {
  late int _year;
  late int _month;
  int? _day;

  @override
  void initState() {
    super.initState();
    _year = widget.initialValue.year;
    _month = widget.initialValue.month;
    _day = widget.initialValue.day;
  }

  int get _daysInMonth => DateUtils.getDaysInMonth(_year, _month);

  @override
  Widget build(BuildContext context) {
    final localToday = DateTime.now().toLocal();
    final firstYear = localToday.year - 100;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('When was this?',
                style: AppTheme.english(size: 22, weight: FontWeight.w800)),
            const SizedBox(height: 5),
            Text('연도와 월은 필수이고, 정확한 날짜는 선택 사항이에요.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.secondaryText,
                    )),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _DateDropdown<int>(
                    label: '연도',
                    value: _year,
                    values: [
                      for (var year = localToday.year;
                          year >= firstYear;
                          year--)
                        year,
                    ],
                    textFor: (value) => '$value년',
                    onChanged: (value) => setState(() {
                      _year = value;
                      _clampDay();
                    }),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _DateDropdown<int>(
                    label: '월',
                    value: _month,
                    values: [for (var month = 1; month <= 12; month++) month],
                    textFor: (value) => '$value월',
                    onChanged: (value) => setState(() {
                      _month = value;
                      _clampDay();
                    }),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _day ?? 0,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: '일 (선택)'),
                    items: [
                      const DropdownMenuItem<int>(
                        value: 0,
                        child: Text('모름'),
                      ),
                      for (var day = 1; day <= _daysInMonth; day++)
                        DropdownMenuItem<int>(
                          value: day,
                          child: Text('$day일'),
                        ),
                    ],
                    onChanged: (value) =>
                        setState(() => _day = value == 0 ? null : value),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                TextButton.icon(
                  onPressed: () => setState(() {
                    _year = localToday.year;
                    _month = localToday.month;
                    _day = localToday.day;
                  }),
                  icon: const Icon(Icons.today_outlined, size: 18),
                  label: const Text('오늘'),
                ),
                TextButton(
                  onPressed: () => setState(() => _day = null),
                  child: const Text('정확한 날짜는 기억나지 않아요'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(
                  TasteExperienceDate(year: _year, month: _month, day: _day),
                ),
                child: const Text('날짜 적용하기'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _clampDay() {
    if (_day != null && _day! > _daysInMonth) _day = _daysInMonth;
  }
}

class _DateDropdown<T> extends StatelessWidget {
  const _DateDropdown({
    required this.label,
    required this.value,
    required this.values,
    required this.textFor,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<T> values;
  final String Function(T value) textFor;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: values
          .map((item) => DropdownMenuItem<T>(
                value: item,
                child: Text(textFor(item)),
              ))
          .toList(),
      onChanged: (value) {
        if (value != null) onChanged(value);
      },
    );
  }
}

class _PhotoPicker extends StatelessWidget {
  const _PhotoPicker({required this.imagePath, required this.onTap});
  final String imagePath;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.5,
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: imagePath.isEmpty
              ? const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_a_photo_outlined,
                        size: 36, color: AppColors.primary),
                    SizedBox(height: 10),
                    Text('사진 추가하기'),
                    SizedBox(height: 4),
                    Text('사진 없이도 기록할 수 있어요',
                        style: TextStyle(
                            fontSize: 12, color: AppColors.secondaryText)),
                  ],
                )
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    AssetOrFileImage(path: imagePath),
                    Positioned(
                      right: 12,
                      bottom: 12,
                      child: CircleAvatar(
                        backgroundColor: Colors.white.withOpacity(.94),
                        child: const Icon(Icons.edit_outlined,
                            color: AppColors.text),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
