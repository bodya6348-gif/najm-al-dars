import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_exception.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/content_providers.dart';
import '../../../core/widgets/feedback.dart';
import '../../../models/category.dart';
import '../../../models/lesson.dart';
import '../../../services/data_service.dart';
import '../lesson_form_screen.dart';

/// إدارة المحتوى: الأقسام (المادة/الصف) والدروس.
class ContentTab extends StatefulWidget {
  const ContentTab({super.key});

  @override
  State<ContentTab> createState() => _ContentTabState();
}

class _ContentTabState extends State<ContentTab> {
  int _segment = 0; // 0 = الدروس، 1 = الأقسام

  Future<void> _run(Future<void> Function() action, String success) async {
    try {
      await action();
      if (mounted) showAppSnack(context, success);
    } catch (e) {
      if (mounted) {
        showAppSnack(context, AppException.from(e).message, error: true);
      }
    }
  }

  String? _categoryValidator(String? v) =>
      Validators.requiredText(v, 'اسم القسم', max: 60);

  Future<void> _addCategory() async {
    final data = context.read<DataService>();
    final name = await textInputDialog(
      context,
      title: 'قسم جديد',
      label: 'اسم القسم (مثال: رياضيات - الصف الأول)',
      validator: _categoryValidator,
      confirmLabel: 'إضافة',
    );
    if (name == null) return;
    await _run(() => data.addCategory(name), 'تمت إضافة القسم');
  }

  Future<void> _renameCategory(LessonCategory c) async {
    final data = context.read<DataService>();
    final name = await textInputDialog(
      context,
      title: 'تعديل القسم',
      label: 'اسم القسم',
      initial: c.name,
      validator: _categoryValidator,
    );
    if (name == null || name == c.name) return;
    await _run(() => data.renameCategory(c.id, name), 'تم تعديل القسم');
  }

  Future<void> _deleteCategory(LessonCategory c) async {
    final data = context.read<DataService>();
    final ok = await confirmDialog(
      context,
      title: 'حذف القسم',
      message: 'هل تريد حذف القسم "${c.name}"؟',
      confirmLabel: 'حذف',
      destructive: true,
    );
    if (!ok) return;
    await _run(() => data.deleteCategory(c.id), 'تم حذف القسم');
  }

  Future<void> _deleteLesson(Lesson l) async {
    final data = context.read<DataService>();
    final ok = await confirmDialog(
      context,
      title: 'حذف الدرس',
      message: 'هل تريد حذف الدرس "${l.title}"؟ لا يمكن التراجع عن ذلك.',
      confirmLabel: 'حذف',
      destructive: true,
    );
    if (!ok) return;
    await _run(() => data.deleteLesson(l.id), 'تم حذف الدرس');
  }

  void _openLessonForm({Lesson? lesson}) {
    Navigator.of(context).push(smoothRoute(
      ContentProviders(child: LessonFormScreen(lesson: lesson)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lessons = context.watch<List<Lesson>?>();
    final categories = context.watch<List<LessonCategory>?>();

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.navyDeep,
        onPressed: () {
          if (_segment == 1) {
            _addCategory();
          } else if ((categories ?? const []).isEmpty) {
            showAppSnack(context, 'أضف قسمًا أولًا قبل إضافة الدروس',
                error: true);
            setState(() => _segment = 1);
          } else {
            _openLessonForm();
          }
        },
        icon: const Icon(Icons.add_rounded),
        label: Text(_segment == 1 ? 'قسم جديد' : 'درس جديد',
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: SafeArea(
        child: ResponsiveCenter(
          maxWidth: 900,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Text(
                  'إدارة المحتوى',
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SegmentedButton<int>(
                  segments: [
                    ButtonSegment(
                      value: 0,
                      icon: const Icon(Icons.menu_book_rounded),
                      label: Text('الدروس (${lessons?.length ?? 0})'),
                    ),
                    ButtonSegment(
                      value: 1,
                      icon: const Icon(Icons.folder_copy_rounded),
                      label: Text('الأقسام (${categories?.length ?? 0})'),
                    ),
                  ],
                  selected: {_segment},
                  onSelectionChanged: (s) =>
                      setState(() => _segment = s.first),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: _segment == 0
                      ? _buildLessons(lessons, categories)
                      : _buildCategories(lessons, categories),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLessons(
      List<Lesson>? lessons, List<LessonCategory>? categories) {
    if (lessons == null || categories == null) {
      return const CenteredLoader(key: ValueKey('l-loading'));
    }
    if (lessons.isEmpty) {
      return const EmptyState(
        key: ValueKey('l-empty'),
        icon: Icons.menu_book_outlined,
        title: 'لا توجد دروس',
        subtitle: 'اضغط "درس جديد" لإضافة أول درس',
      );
    }
    return ListView.separated(
      key: const ValueKey('lessons'),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
      itemCount: lessons.length,
      separatorBuilder: (_, i) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final l = lessons[i];
        return SoftCard(
          padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
          onTap: () => _openLessonForm(lesson: l),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: AppColors.indigoGradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.article_rounded, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                    Text(categories.nameOf(l.categoryId),
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'تعديل',
                icon: const Icon(Icons.edit_rounded),
                onPressed: () => _openLessonForm(lesson: l),
              ),
              IconButton(
                tooltip: 'حذف',
                color: AppColors.danger,
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () => _deleteLesson(l),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCategories(
      List<Lesson>? lessons, List<LessonCategory>? categories) {
    if (categories == null) {
      return const CenteredLoader(key: ValueKey('c-loading'));
    }
    if (categories.isEmpty) {
      return const EmptyState(
        key: ValueKey('c-empty'),
        icon: Icons.folder_open_rounded,
        title: 'لا توجد أقسام',
        subtitle: 'أنشئ قسمًا لكل مادة أو صف، ثم أضف الدروس إليه',
      );
    }
    return ListView.separated(
      key: const ValueKey('categories'),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
      itemCount: categories.length,
      separatorBuilder: (_, i) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final c = categories[i];
        final count =
            (lessons ?? const <Lesson>[]).where((l) => l.categoryId == c.id).length;
        return SoftCard(
          padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.folder_rounded,
                    color: Color(0xFFD08A0E)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.name,
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                    Text('$count درس',
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'تعديل',
                icon: const Icon(Icons.edit_rounded),
                onPressed: () => _renameCategory(c),
              ),
              IconButton(
                tooltip: 'حذف',
                color: AppColors.danger,
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () => _deleteCategory(c),
              ),
            ],
          ),
        );
      },
    );
  }
}
