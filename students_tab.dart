import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/content_providers.dart';
import '../../../models/lesson.dart';
import '../../../models/student.dart';
import '../student_details_screen.dart';

/// قائمة الطلاب مع البحث بالاسم أو اسم المستخدم.
class StudentsTab extends StatefulWidget {
  const StudentsTab({super.key});

  @override
  State<StudentsTab> createState() => _StudentsTabState();
}

class _StudentsTabState extends State<StudentsTab> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final students = context.watch<List<Student>?>();
    final lessons = context.watch<List<Lesson>?>() ?? const <Lesson>[];
    final lessonIds = lessons.map((l) => l.id).toSet();

    final q = _query.trim().toLowerCase();
    final filtered = (students ?? const <Student>[])
        .where((s) =>
            q.isEmpty ||
            s.fullName.toLowerCase().contains(q) ||
            s.username.contains(q))
        .toList();

    return SafeArea(
      child: ResponsiveCenter(
        maxWidth: 900,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Row(
                children: [
                  Text(
                    'الطلاب',
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(width: 10),
                  if (students != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.gold.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text('${students.length}',
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
              child: TextField(
                controller: _search,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: 'ابحث بالاسم أو اسم المستخدم',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'مسح',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _search.clear();
                            setState(() => _query = '');
                          },
                        ),
                ),
              ),
            ),
            Expanded(
              child: students == null
                  ? const CenteredLoader()
                  : filtered.isEmpty
                      ? EmptyState(
                          icon: Icons.person_search_rounded,
                          title: q.isEmpty
                              ? 'لا يوجد طلاب مسجلون بعد'
                              : 'لا توجد نتائج مطابقة',
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                          itemCount: filtered.length,
                          separatorBuilder: (_, i) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, i) {
                            final s = filtered[i];
                            final done = s.completedLessons
                                .where(lessonIds.contains)
                                .length;
                            return _StudentCard(
                              student: s,
                              done: done,
                              total: lessons.length,
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StudentCard extends StatelessWidget {
  const _StudentCard({
    required this.student,
    required this.done,
    required this.total,
  });

  final Student student;
  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final value = total == 0 ? 0.0 : done / total;
    return SoftCard(
      padding: const EdgeInsets.all(14),
      onTap: () => Navigator.of(context).push(smoothRoute(
        ContentProviders(child: StudentDetailsScreen(studentId: student.uid)),
      )),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.indigo.withValues(alpha: 0.12),
                child: Text(
                  student.fullName.isNotEmpty
                      ? student.fullName.characters.first
                      : '?',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student.fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      '@${student.username}',
                      textDirection: TextDirection.ltr,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    Formatters.percent(done, total),
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  Text('$done / $total', style: theme.textTheme.bodySmall),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: value,
              minHeight: 6,
              color: AppColors.gold,
              backgroundColor: AppColors.navy.withValues(alpha: 0.08),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.access_time_rounded,
                  size: 14,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5)),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'آخر دخول: ${Formatters.dateTime(student.lastLoginAt)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
