import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/content_providers.dart';
import '../../models/owner.dart';
import '../../models/student.dart';
import '../../services/data_service.dart';
import 'tabs/content_tab.dart';
import 'tabs/overview_tab.dart';
import 'tabs/owners_tab.dart';
import 'tabs/students_tab.dart';

/// لوحة التحكم الإدارية.
class OwnerShell extends StatefulWidget {
  const OwnerShell({super.key});

  @override
  State<OwnerShell> createState() => _OwnerShellState();
}

class _OwnerShellState extends State<OwnerShell> {
  int _index = 0;

  void _go(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    final data = context.read<DataService>();
    final pages = <Widget>[
      OverviewTab(onNavigate: _go),
      const StudentsTab(),
      const ContentTab(),
      const OwnersTab(),
    ];

    return ContentProviders(
      child: MultiProvider(
        providers: [
          StreamProvider<List<Student>?>(
            create: (_) => data.studentsStream(),
            initialData: null,
            catchError: (context, error) => const <Student>[],
          ),
          StreamProvider<List<Owner>?>(
            create: (_) => data.ownersStream(),
            initialData: null,
            catchError: (context, error) => const <Owner>[],
          ),
        ],
        child: PopScope(
          canPop: _index == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _go(0);
          },
          child: Scaffold(
            body: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: KeyedSubtree(key: ValueKey(_index), child: pages[_index]),
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: _go,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard_rounded),
                  label: 'لوحة التحكم',
                ),
                NavigationDestination(
                  icon: Icon(Icons.groups_outlined),
                  selectedIcon: Icon(Icons.groups_rounded),
                  label: 'الطلاب',
                ),
                NavigationDestination(
                  icon: Icon(Icons.library_books_outlined),
                  selectedIcon: Icon(Icons.library_books_rounded),
                  label: 'المحتوى',
                ),
                NavigationDestination(
                  icon: Icon(Icons.admin_panel_settings_outlined),
                  selectedIcon: Icon(Icons.admin_panel_settings_rounded),
                  label: 'المسؤولون',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
