import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_exception.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/feedback.dart';
import '../../models/lesson.dart';
import '../../services/data_service.dart';
import '../../state/session_controller.dart';

/// صفحة عرض الدرس مع زر "تعليم كمكتمل".
class LessonDetailsScreen extends StatefulWidget {
  const LessonDetailsScreen({
    super.key,
    required this.lesson,
    required this.categoryName,
  });

  final Lesson lesson;
  final String categoryName;

  @override
  State<LessonDetailsScreen> createState() => _LessonDetailsScreenState();
}

class _LessonDetailsScreenState extends State<LessonDetailsScreen> {
  bool _saving = false;

  Future<void> _toggle(bool currentlyCompleted) async {
    final student = context.read<SessionController>().student;
    if (student == null) return;
    setState(() => _saving = true);
    try {
      await context.read<DataService>().setLessonCompleted(
            student.uid,
            widget.lesson.id,
            completed: !currentlyCompleted,
          );
      if (!mounted) return;
      showAppSnack(
        context,
        currentlyCompleted
            ? 'تم إلغاء تعليم الدرس كمكتمل'
            : 'أحسنت! تم تعليم الدرس كمكتمل',
      );
    } catch (e) {
      if (!mounted) return;
      showAppSnack(context, AppException.from(e).message, error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final student = context.watch<SessionController>().student;
    final completed = student?.hasCompleted(widget.lesson.id) ?? false;

    return Scaffold(
      appBar: AppBar(title: const Text('الدرس')),
      body: SafeArea(
        child: ResponsiveCenter(
          maxWidth: 760,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
            children: [
              FadeSlideIn(
                child: Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: AppColors.heroGradient,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.gold.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          widget.categoryName,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: AppColors.goldSoft,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        widget.lesson.title,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'آخر تحديث: ${Formatters.date(widget.lesson.updatedAt ?? widget.lesson.createdAt)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              FadeSlideIn(
                delay: const Duration(milliseconds: 120),
                child: SoftCard(
                  padding: const EdgeInsets.all(22),
                  child: SelectableText(
                    widget.lesson.content,
                    style: theme.textTheme.bodyLarge?.copyWith(height: 1.9),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: ResponsiveCenter(
            maxWidth: 760,
            child: GradientButton(
              label: completed ? 'مكتمل ✓ (اضغط للإلغاء)' : 'تعليم كمكتمل',
              icon: completed
                  ? Icons.undo_rounded
                  : Icons.check_circle_outline_rounded,
              gradient: completed
                  ? const LinearGradient(
                      colors: [Color(0xFF2BC08F), AppColors.success])
                  : AppColors.goldGradient,
              foreground: completed ? Colors.white : AppColors.navyDeep,
              loading: _saving,
              onPressed: student == null ? null : () => _toggle(completed),
            ),
          ),
        ),
      ),
    );
  }
}
