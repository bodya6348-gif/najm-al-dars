import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_exception.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/feedback.dart';
import '../../services/auth_service.dart';

/// إنشاء حساب مسؤول جديد (متاح للمسؤولين فقط).
class AddOwnerScreen extends StatefulWidget {
  const AddOwnerScreen({super.key});

  @override
  State<AddOwnerScreen> createState() => _AddOwnerScreenState();
}

class _AddOwnerScreenState extends State<AddOwnerScreen> {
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
      await context.read<AuthService>().createOwnerAccount(
            fullName: _fullName.text,
            username: _username.text,
            password: _password.text,
          );
      if (!mounted) return;
      showAppSnack(context, 'تم إنشاء حساب المسؤول بنجاح');
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      showAppSnack(context, AppException.from(e).message, error: true);
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('مسؤول جديد')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ResponsiveCenter(
            maxWidth: 480,
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline_rounded,
                            color: Color(0xFFB07209)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'سيتمكن هذا الحساب من إدارة الطلاب والمحتوى والمسؤولين. شارك بيانات الدخول معه بطريقة آمنة.',
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  AppTextField(
                    controller: _fullName,
                    label: 'الاسم الكامل',
                    icon: Icons.badge_outlined,
                    validator: Validators.fullName,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _username,
                    label: 'اسم المستخدم',
                    hint: 'أحرف إنجليزية وأرقام و _ فقط',
                    icon: Icons.alternate_email_rounded,
                    keyboardType: TextInputType.visiblePassword,
                    textDirection: TextDirection.ltr,
                    validator: Validators.username,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _password,
                    label: 'كلمة المرور',
                    icon: Icons.lock_outline_rounded,
                    isPassword: true,
                    validator: Validators.newPassword,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _confirm,
                    label: 'تأكيد كلمة المرور',
                    icon: Icons.lock_reset_rounded,
                    isPassword: true,
                    textInputAction: TextInputAction.done,
                    validator: (v) =>
                        Validators.confirmPassword(v, _password.text),
                    onSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: 28),
                  GradientButton(
                    label: 'إنشاء حساب المسؤول',
                    icon: Icons.verified_user_rounded,
                    gradient: AppColors.heroGradient,
                    loading: _loading,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
