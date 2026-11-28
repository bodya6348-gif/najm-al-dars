import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/common.dart';
import '../../../core/widgets/content_providers.dart';
import '../../../models/category.dart';
import '../../../models/lesson.dart';
import '../../../state/session_controller.dart';
import '../widgets/lesson_tile.dart';

/// قسم الدروس: تصفية حسب القسم (المادة/الصف).
class LessonsTab extends StatefulWidget {
  const LessonsTab({super.key});

  @override
  State<LessonsTab> createState() => _LessonsTabState();
}

class _LessonsTabState extends State<LessonsTab> {
  String? _categoryId; // null = الكل

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final student = context.watch<SessionController>().student;
    final lessons = context.watch<List<Lesson>?>();
    final categories = context.watch<List<LessonCategory>?>();

    final cats = categories ?? const <LessonCategory>[];
    // إذا حُذف القسم المختار نعود إلى "الكل".
    final selected =
        cats.any((c) => c.id == _categoryId) ? _categoryId : null;
    final visible = (lessons ?? const <Lesson>[])
        .where((l) => selected == null || l.categoryId == selected)
        .toList();

    return SafeArea(
      child: ResponsiveCenter(
        maxWidth: 900,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Text(
                'الدروس',
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w900),
              ),
            ),
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _chip('الكل', selected == null,
                      () => setState(() => _categoryId = null)),
                  ...cats.map((c) => _chip(c.name, selected == c.id,
                      () => setState(() => _categoryId = c.id))),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: lessons == null || student == null
                  ? const CenteredLoader()
                  : visible.isEmpty
                      ? const EmptyState(
                          icon: Icons.menu_book_outlined,
                          title: 'لا توجد دروس في هذا القسم',
                        )
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            // عمودان على الشاشات العريضة (الأجهزة اللوحية).
                            final columns =
                                constraints.maxWidth >= 680 ? 2 : 1;
                            return GridView.builder(
                              padding:
                                  const EdgeInsets.fromLTRB(20, 8, 20, 24),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columns,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                mainAxisExtent: 112,
                              ),
                              itemCount: visible.length,
                              itemBuilder: (context, i) {
                                final lesson = visible[i];
                                return FadeSlideIn(
                                  delay: Duration(
                                      milliseconds: (i * 50).clamp(0, 400)),
                                  child: LessonTile(
                                    lesson: lesson,
                                    categoryName: cats.nameOf(lesson.categoryId),
                                    completed: student.hasCompleted(lesson.id),
                                  ),
                                );
                              },
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        labelStyle: const TextStyle(fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
    );
  }
}
