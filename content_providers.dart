import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../models/category.dart';
import '../../models/lesson.dart';
import '../../services/data_service.dart';

/// يوفّر الأقسام والدروس بشكل مباشر (Real-time) لكل الشاشات تحته.
/// القيمة null تعني "جارٍ التحميل".
class ContentProviders extends StatelessWidget {
  const ContentProviders({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final data = context.read<DataService>();
    return MultiProvider(
      providers: [
        StreamProvider<List<LessonCategory>?>(
          create: (_) => data.categoriesStream(),
          initialData: null,
          catchError: (context, error) => const <LessonCategory>[],
        ),
        StreamProvider<List<Lesson>?>(
          create: (_) => data.lessonsStream(),
          initialData: null,
          catchError: (context, error) => const <Lesson>[],
        ),
      ],
      child: child,
    );
  }
}

extension ContentLookup on List<LessonCategory> {
  String nameOf(String id) {
    for (final c in this) {
      if (c.id == id) return c.name;
    }
    return 'بدون قسم';
  }
}
