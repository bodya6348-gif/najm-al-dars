import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_exception.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/feedback.dart';
import '../../../services/data_service.dart';
import '../../../state/session_controller.dart';
import '../../../state/theme_controller.dart';
import '../../shared/change_password_screen.dart';

/// قسم الإعدادات للطالب.
class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key});

  Future<void> _editName(BuildContext context) async {
    final session = context.read<SessionController>();
    final data = context.read<DataService>();
    final student = session.student;
    if (student == null) return;
    final newName = await textInputDialog(
      context,
      title: 'تعديل الاسم الكامل',
      label: 'الاسم الكامل',
      initial: student.fullName,
      validator: Validators.fullName,
    );
    if (newName == null || !context.mounted) return;
    if (Validators.normalizeName(newName) == student.fullName) return;
    try {
      await data.updateFullName(student.uid, newName);
      if (context.mounted) showAppSnack(context, 'تم تحديث الاسم');
    } catch (e) {
      if (context.mounted) {
        showAppSnack(context, AppException.from(e).message, error: true);
      }
    }
  }

  Future<void> _logout(BuildContext context) async {
    final ok = await confirmDialog(
      context,
      title: 'تسجيل الخروج',
      message: 'هل تريد تسجيل الخروج من حسابك؟',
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
    final themeController = context.watch<ThemeController>();

    return SafeArea(
      child: ResponsiveCenter(
        maxWidth: 760,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Text(
              'الإعدادات',
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 16),
            const SettingsGroupLabel('المظهر'),
            SoftCard(
              padding: EdgeInsets.zero,
              child: SwitchListTile(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                secondary: const SettingsIcon(Icons.dark_mode_rounded),
                title: const Text('الوضع الليلي',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                value: themeController.isDark(context),
                onChanged: themeController.setDark,
              ),
            ),
            const SizedBox(height: 18),
            const SettingsGroupLabel('الحساب'),
            SoftCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  SettingsTile(
                    icon: Icons.edit_rounded,
                    title: 'تعديل الاسم الكامل',
                    onTap: () => _editName(context),
                  ),
                  const Divider(height: 1, indent: 64),
                  SettingsTile(
                    icon: Icons.password_rounded,
                    title: 'تغيير كلمة المرور',
                    onTap: () => Navigator.of(context)
                        .push(smoothRoute(const ChangePasswordScreen())),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SoftCard(
              padding: EdgeInsets.zero,
              child: SettingsTile(
                icon: Icons.logout_rounded,
                title: 'تسجيل الخروج',
                color: AppColors.danger,
                onTap: () => _logout(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SettingsGroupLabel extends StatelessWidget {
  const SettingsGroupLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 6, bottom: 8),
      child: Text(
        text,
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class SettingsIcon extends StatelessWidget {
  const SettingsIcon(this.icon, {super.key, this.color});
  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: c, size: 22),
    );
  }
}

class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      leading: SettingsIcon(icon, color: color),
      title: Text(
        title,
        style: TextStyle(fontWeight: FontWeight.w700, color: color),
      ),
      trailing: Icon(Icons.chevron_left_rounded, color: color),
      onTap: onTap,
    );
  }
}
