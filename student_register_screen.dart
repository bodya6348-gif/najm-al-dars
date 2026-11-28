import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_exception.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/auth_scaffold.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/feedback.dart';
import '../../../state/session_controller.dart';
import 'student_login_screen.dart';

class StudentRegisterScreen extends StatefulWidget {
  const StudentRegisterScreen({super.key});

  @override
  State<StudentRegisterScreen> createState() => _StudentRegisterScreenState();
}

class _StudentRegisterScreenState extends State<StudentRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullName = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _fullName.dispose();
    _username.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _loading = true);
    try {
      await context.read<SessionController>().registerStudent(
            fullName: _fullName.text,
            username: _username.text,
            password: _password.text,
          );
      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      if (!mounted) return;
      showAppSnack(context, AppException.from(e).message, error: true);
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AuthScaffold(
      title: 'إنشاء حساب جديد',
      subtitle: 'املأ البيانات التالية لإنشاء حسابك',
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _fullName,
                label: 'الاسم الكامل',
                icon: Icons.badge_outlined,
                keyboardType: TextInputType.name,
                autofillHints: const [AutofillHints.name],
                validator: Validators.fullName,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _username,
                label: 'اسم المستخدم',
                hint: 'مثال: ahmed_2010',
                icon: Icons.alternate_email_rounded,
                keyboardType: TextInputType.visiblePassword,
                textDirection: TextDirection.ltr,
                autofillHints: const [AutofillHints.newUsername],
                validator: Validators.username,
              ),
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 8, top: 6),
                child: Text(
                  'أحرف إنجليزية وأرقام و _ فقط، من 3 إلى 20 حرفًا',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _password,
                label: 'كلمة المرور',
                icon: Icons.lock_outline_rounded,
                isPassword: true,
                autofillHints: const [AutofillHints.newPassword],
                validator: Validators.newPassword,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _confirm,
                label: 'تأكيد كلمة المرور',
                icon: Icons.lock_reset_rounded,
                isPassword: true,
                textInputAction: TextInputAction.done,
                validator: (v) => Validators.confirmPassword(v, _password.text),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 28),
              GradientButton(
                label: 'إنشاء الحساب',
                icon: Icons.check_circle_outline_rounded,
                gradient: AppColors.goldGradient,
                foreground: AppColors.navyDeep,
                loading: _loading,
                onPressed: _submit,
              ),
              const SizedBox(height: 14),
              TextButton(
                onPressed: _loading
                    ? null
                    : () => Navigator.of(context).pushReplacement(
                        smoothRoute(const StudentLoginScreen())),
                child: const Text('لديك حساب بالفعل؟ سجّل الدخول'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
