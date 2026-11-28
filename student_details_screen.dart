import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/content_providers.dart';
import '../../models/category.dart';
import '../../models/lesson.dart';
import '../../models/student.dart';
import '../../services/data_service.dart';
import '../student/widgets/progress_ring.dart';

/// متابعة بيانات طالب: معلوماته والدروس المكتملة وغير المكتملة.
class StudentDetailsScreen extends StatefulWidget {
  const StudentDetailsScreen({super.key, required this.studentId});

  final String studentId;

  @override
  State<StudentDetailsScreen> createState() => _StudentDetailsScreenState();
}

class _StudentDetailsScreenState extends State<StudentDetailsScreen> {
  late final Stream<Student?> _stream =
      context.read<DataService>().studentStream(widget.studentId);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lessons = context.watch<List<Lesson>?>();
    final categories =
        context.watch<List<LessonCategory>?>() ?? const <LessonCategory>[];

    return Scaffold(
      appBar: AppBar(title: const Text('بيانات الطالب')),
      body: StreamBuilder<Student?>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) {
            return const ErrorView(message: 'تعذّر تحميل بيانات الطالب');
          }
          if (!snap.hasData && snap.connectionState == ConnectionState.waiting) {
            return const CenteredLoader();
          }
          final student = snap.data;
          if (student == null) {
            return const EmptyState(
              icon: Icons.person_off_rounded,
              title: 'هذا الطالب غير موجود',
            );
          }
          if (lessons == null) return const CenteredLoader();

          final completed =
              lessons.where((l) => student.hasCompleted(l.id)).toList();
          final pending =
              lessons.where((l) => !student.hasCompleted(l.id)).toList();

          return SafeArea(
            child: ResponsiveCenter(
              maxWidth: 760,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: AppColors.heroGradient,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                student.fullName,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                '@${student.username}',
                                textDirection: TextDirection.ltr,
                                style: const TextStyle(
                                  color: AppColors.goldSoft,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'تاريخ التسجيل: ${Formatters.date(student.createdAt)}',
                                style: TextStyle(
                                    color:
                                        Colors.white.withValues(alpha: 0.8)),
                              ),
                              Text(
                                'آخر دخول: ${Formatters.dateTime(student.lastLoginAt)}',
                                style: TextStyle(
                                    color:
                                        Colors.white.withValues(alpha: 0.8)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        ProgressRing(
                          done: completed.length,
                          total: lessons.length,
                          size: 84,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  _SectionTitle(
                    'الدروس المكتملة (${completed.length})',
                    color: AppColors.success,
                  ),
                  if (completed.isEmpty)
                    const _Hint('لم يكمل هذا الطالب أي درس بعد')
                  else
                    ...completed.map((l) => _LessonRow(
                          lesson: l,
                          categoryName: categories.nameOf(l.categoryId),
                          done: true,
                        )),
                  const SizedBox(height: 18),
                  _SectionTitle(
                    'دروس لم تكتمل (${pending.length})',
                    color: const Color(0xFFD08A0E),
                  ),
                  if (pending.isEmpty)
                    const _Hint('أكمل الطالب جميع الدروس 🎉')
                  else
                    ...pending.map((l) => _LessonRow(
                          lesson: l,
                          categoryName: categories.nameOf(l.categoryId),
                          done: false,
                        )),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {required this.color});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 22,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      child: Text(
        text,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
        ),
      ),
    );
  }
}

class _LessonRow extends StatelessWidget {
  const _LessonRow({
    required this.lesson,
    required this.categoryName,
    required this.done,
  });

  final Lesson lesson;
  final String categoryName;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SoftCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Icon(
              done ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
              color: done ? AppColors.success : Colors.grey,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(lesson.title,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(categoryName,
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
