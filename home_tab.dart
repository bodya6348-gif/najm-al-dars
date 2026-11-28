import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/content_providers.dart';
import '../../../models/category.dart';
import '../../../models/lesson.dart';
import '../../../state/session_controller.dart';
import '../widgets/lesson_tile.dart';
import '../widgets/progress_ring.dart';

/// الصفحة الرئيسية الشخصية للطالب.
class HomeTab extends StatelessWidget {
  const HomeTab({super.key, required this.onNavigate});

  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final student = context.watch<SessionController>().student;
    final lessons = context.watch<List<Lesson>?>();
    final categories = context.watch<List<LessonCategory>?>();

    if (student == null) return const CenteredLoader();

    final total = lessons?.length ?? 0;
    final done = lessons == null
        ? 0
        : lessons.where((l) => student.hasCompleted(l.id)).length;
    final nextLessons = (lessons ?? const <Lesson>[])
        .where((l) => !student.hasCompleted(l.id))
        .take(3)
        .toList();

    return SafeArea(
      child: ResponsiveCenter(
        maxWidth: 760,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            FadeSlideIn(
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: AppColors.heroGradient,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.navy.withValues(alpha: 0.3),
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'مرحبًا بك 👋',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.8),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            student.fullName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            lessons == null
                                ? 'جارٍ تحميل الدروس...'
                                : 'أكملت $done من $total درسًا',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.goldSoft,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    ProgressRing(done: done, total: total, size: 92),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            FadeSlideIn(
              delay: const Duration(milliseconds: 100),
              child: Row(
                children: [
                  Expanded(
                    child: _QuickAction(
                      icon: Icons.menu_book_rounded,
                      label: 'الدروس',
                      value: '$total',
                      onTap: () => onNavigate(1),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickAction(
                      icon: Icons.folder_copy_rounded,
                      label: 'الأقسام',
                      value: '${categories?.length ?? 0}',
                      onTap: () => onNavigate(1),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickAction(
                      icon: Icons.emoji_events_rounded,
                      label: 'المكتملة',
                      value: '$done',
                      onTap: () => onNavigate(2),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            Row(
              children: [
                Text(
                  'تابع التعلّم',
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => onNavigate(1),
                  child: const Text('عرض الكل'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (lessons == null)
              const Padding(
                padding: EdgeInsets.all(24),
                child: CenteredLoader(),
              )
            else if (lessons.isEmpty)
              const EmptyState(
                icon: Icons.hourglass_empty_rounded,
                title: 'لا توجد دروس بعد',
                subtitle: 'ستظهر الدروس هنا فور إضافتها',
              )
            else if (nextLessons.isEmpty)
              const EmptyState(
                icon: Icons.workspace_premium_rounded,
                title: 'رائع! أكملت جميع الدروس',
                subtitle: 'أنت نجم الدرس ⭐',
              )
            else
              ...nextLessons.asMap().entries.map(
                    (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: FadeSlideIn(
                        delay: Duration(milliseconds: 150 + entry.key * 80),
                        child: LessonTile(
                          lesson: entry.value,
                          categoryName: (categories ?? const <LessonCategory>[])
                              .nameOf(entry.value.categoryId),
                          completed: false,
                        ),
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SoftCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: const Color(0xFFD08A0E)),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: theme.textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}
