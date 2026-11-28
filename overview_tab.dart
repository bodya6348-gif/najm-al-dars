import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/feedback.dart';
import '../../../models/category.dart';
import '../../../models/lesson.dart';
import '../../../models/owner.dart';
import '../../../models/student.dart';
import '../../../state/session_controller.dart';
import '../../../state/theme_controller.dart';
import '../../shared/change_password_screen.dart';

/// نظرة عامة: إحصائيات سريعة وآخر الطلاب المسجلين.
class OverviewTab extends StatelessWidget {
  const OverviewTab({super.key, required this.onNavigate});

  final ValueChanged<int> onNavigate;

  Future<void> _logout(BuildContext context) async {
    final ok = await confirmDialog(
      context,
      title: 'تسجيل الخروج',
      message: 'هل تريد الخروج من لوحة التحكم؟',
      confirmLabel: 'خروج',
      destructive: true,
    );
    if (ok && context.mounted) {
      await context.read<SessionController>().signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final owner = context.watch<SessionController>().owner;
    final students = context.watch<List<Student>?>();
    final lessons = context.watch<List<Lesson>?>();
    final categories = context.watch<List<LessonCategory>?>();
    final owners = context.watch<List<Owner>?>();
    final themeController = context.watch<ThemeController>();

    final lessonIds = (lessons ?? const <Lesson>[]).map((l) => l.id).toSet();
    final totalCompletions = (students ?? const <Student>[]).fold<int>(
      0,
      (sum, s) => sum + s.completedLessons.where(lessonIds.contains).length,
    );
    final recent = (students ?? const <Student>[]).take(5).toList();

    return SafeArea(
      child: ResponsiveCenter(
        maxWidth: 900,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 20),
              decoration: BoxDecoration(
                gradient: AppColors.heroGradient,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const StarLogo(size: 44, useHero: false),
                      const Spacer(),
                      IconButton(
                        tooltip: 'الوضع الليلي',
                        color: Colors.white,
                        icon: Icon(themeController.isDark(context)
                            ? Icons.light_mode_rounded
                            : Icons.dark_mode_rounded),
                        onPressed: () => themeController
                            .setDark(!themeController.isDark(context)),
                      ),
                      IconButton(
                        tooltip: 'تغيير كلمة المرور',
                        color: Colors.white,
                        icon: const Icon(Icons.password_rounded),
                        onPressed: () => Navigator.of(context)
                            .push(smoothRoute(const ChangePasswordScreen())),
                      ),
                      IconButton(
                        tooltip: 'تسجيل الخروج',
                        color: Colors.white,
                        icon: const Icon(Icons.logout_rounded),
                        onPressed: () => _logout(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'لوحة التحكم',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: AppColors.goldSoft,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'أهلًا، ${owner?.fullName ?? ''}',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            LayoutBuilder(builder: (context, c) {
              final columns = c.maxWidth >= 640 ? 4 : 2;
              final stats = [
                _Stat('الطلاب', students?.length, Icons.groups_rounded,
                    AppColors.indigo, () => onNavigate(1)),
                _Stat('الدروس', lessons?.length, Icons.menu_book_rounded,
                    const Color(0xFFD08A0E), () => onNavigate(2)),
                _Stat('الأقسام', categories?.length,
                    Icons.folder_copy_rounded, AppColors.success,
                    () => onNavigate(2)),
                _Stat('المسؤولون', owners?.length,
                    Icons.admin_panel_settings_rounded,
                    const Color(0xFF9B4DCA), () => onNavigate(3)),
              ];
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  mainAxisExtent: 150,
                ),
                itemCount: stats.length,
                itemBuilder: (context, i) => FadeSlideIn(
                  delay: Duration(milliseconds: i * 70),
                  child: _StatCard(stat: stats[i]),
                ),
              );
            }),
            const SizedBox(height: 12),
            SoftCard(
              child: Row(
                children: [
                  const Icon(Icons.task_alt_rounded,
                      color: AppColors.success, size: 30),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'إجمالي الدروس المكتملة لكل الطلاب',
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Text(
                    '$totalCompletions',
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w900),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Text(
                  'أحدث الطلاب',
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
            const SizedBox(height: 6),
            if (students == null)
              const Padding(
                padding: EdgeInsets.all(24),
                child: CenteredLoader(),
              )
            else if (recent.isEmpty)
              const EmptyState(
                icon: Icons.person_search_rounded,
                title: 'لا يوجد طلاب مسجلون بعد',
              )
            else
              ...recent.map(
                (s) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SoftCard(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor:
                              AppColors.gold.withValues(alpha: 0.2),
                          child: Text(
                            s.fullName.isNotEmpty
                                ? s.fullName.characters.first
                                : '?',
                            style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                color: Color(0xFFB07209)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s.fullName,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800)),
                              Text(
                                'سجّل في ${Formatters.date(s.createdAt)}',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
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

class _Stat {
  const _Stat(this.label, this.value, this.icon, this.color, this.onTap);
  final String label;
  final int? value;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.stat});
  final _Stat stat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SoftCard(
      onTap: stat.onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: stat.color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(stat.icon, color: stat.color),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                stat.value?.toString() ?? '…',
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w900),
              ),
              Text(
                stat.label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
