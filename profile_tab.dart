import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/common.dart';
import '../../../models/category.dart';
import '../../../models/lesson.dart';
import '../../../state/session_controller.dart';
import '../widgets/progress_ring.dart';

/// قسم "حسابي": بيانات الطالب وتقدّمه.
class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final student = context.watch<SessionController>().student;
    final lessons = context.watch<List<Lesson>?>() ?? const <Lesson>[];
    final categories =
        context.watch<List<LessonCategory>?>() ?? const <LessonCategory>[];

    if (student == null) return const CenteredLoader();

    final done = lessons.where((l) => student.hasCompleted(l.id)).length;
    final initial =
        student.fullName.isNotEmpty ? student.fullName.characters.first : '?';

    return SafeArea(
      child: ResponsiveCenter(
        maxWidth: 760,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Text(
              'حسابي',
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 16),
            FadeSlideIn(
              child: SoftCard(
                child: Column(
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppColors.goldGradient,
                      ),
                      child: Text(
                        initial,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: AppColors.navyDeep,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      student.fullName,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    Text(
                      '@${student.username}',
                      textDirection: TextDirection.ltr,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Divider(height: 1),
                    _InfoRow(
                      icon: Icons.calendar_month_rounded,
                      label: 'تاريخ التسجيل',
                      value: Formatters.date(student.createdAt),
                    ),
                    _InfoRow(
                      icon: Icons.access_time_rounded,
                      label: 'آخر دخول',
                      value: Formatters.dateTime(student.lastLoginAt),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            FadeSlideIn(
              delay: const Duration(milliseconds: 100),
              child: SoftCard(
                child: Row(
                  children: [
                    ProgressRing(
                      done: done,
                      total: lessons.length,
                      size: 84,
                      onDark: false,
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'تقدّمي',
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 4),
                          Text('أكملت $done من ${lessons.length} درسًا'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (categories.isNotEmpty) ...[
              const SizedBox(height: 22),
              Text(
                'التقدّم حسب القسم',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 10),
              ...categories.map((c) {
                final inCat =
                    lessons.where((l) => l.categoryId == c.id).toList();
                final doneInCat =
                    inCat.where((l) => student.hasCompleted(l.id)).length;
                final value = inCat.isEmpty ? 0.0 : doneInCat / inCat.length;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SoftCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                c.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800),
                              ),
                            ),
                            Text('$doneInCat / ${inCat.length}'),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: value,
                            minHeight: 8,
                            color: AppColors.gold,
                            backgroundColor:
                                AppColors.navy.withValues(alpha: 0.08),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Row(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          Text(label,
              style: TextStyle(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
          const Spacer(),
          Flexible(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
