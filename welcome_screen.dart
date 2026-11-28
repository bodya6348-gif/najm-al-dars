import 'package:flutter/material.dart';

import '../../config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../owner/owner_login_screen.dart';
import '../student/auth/student_choice_screen.dart';

/// الشاشة الرئيسية: اختيار نوع الحساب (طالب / Owner).
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.heroGradient),
        child: Stack(
          children: [
            const _Decor(),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24, vertical: 32),
                  child: ResponsiveCenter(
                    maxWidth: 460,
                    child: Column(
                      children: [
                        const FadeSlideIn(child: StarLogo(size: 116)),
                        const SizedBox(height: 26),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 120),
                          child: Text(
                            AppConfig.appName,
                            style: theme.textTheme.displaySmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 200),
                          child: Text(
                            'اختر نوع الحساب للمتابعة',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.75),
                            ),
                          ),
                        ),
                        const SizedBox(height: 44),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 300),
                          child: _AccountCard(
                            title: 'حساب طالب',
                            subtitle: 'سجّل دخولك أو أنشئ حسابًا جديدًا',
                            icon: Icons.school_rounded,
                            gradient: AppColors.goldGradient,
                            foreground: AppColors.navyDeep,
                            onTap: () => Navigator.of(context)
                                .push(smoothRoute(const StudentChoiceScreen())),
                          ),
                        ),
                        const SizedBox(height: 16),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 400),
                          child: _AccountCard(
                            title: 'حساب Owner',
                            subtitle: 'دخول المسؤولين إلى لوحة التحكم',
                            icon: Icons.admin_panel_settings_rounded,
                            gradient: LinearGradient(colors: [
                              Colors.white.withValues(alpha: 0.14),
                              Colors.white.withValues(alpha: 0.06),
                            ]),
                            foreground: Colors.white,
                            bordered: true,
                            onTap: () => Navigator.of(context)
                                .push(smoothRoute(const OwnerLoginScreen())),
                          ),
                        ),
                      ],
                    ),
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

class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.foreground,
    required this.onTap,
    this.bordered = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Gradient gradient;
  final Color foreground;
  final VoidCallback onTap;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: title,
      child: Pressable(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(24),
            border: bordered
                ? Border.all(color: Colors.white.withValues(alpha: 0.2))
                : null,
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: foreground.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, color: foreground, size: 30),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: foreground.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_back_ios_new_rounded,
                  color: foreground, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

/// دوائر زخرفية خفيفة في الخلفية.
class _Decor extends StatelessWidget {
  const _Decor();

  @override
  Widget build(BuildContext context) {
    Widget circle(double size, double opacity) => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.gold.withValues(alpha: opacity),
          ),
        );
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(top: -80, left: -60, child: circle(240, 0.07)),
          Positioned(bottom: -100, right: -80, child: circle(300, 0.05)),
          Positioned(top: 160, right: -40, child: circle(110, 0.06)),
        ],
      ),
    );
  }
}
