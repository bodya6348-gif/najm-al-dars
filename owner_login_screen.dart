import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_exception.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/auth_scaffold.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/feedback.dart';
import '../../state/session_controller.dart';

/// دخول المسؤول: منفصل عن الطلاب، ويُرفض أي حساب ليس له صلاحية في `admins`.
class OwnerLoginScreen extends StatefulWidget {
  const OwnerLoginScreen({super.key});

  @override
  State<OwnerLoginScreen> createState() => _OwnerLoginScreenState();
}

class _OwnerLoginScreenState extends State<OwnerLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _loading = true);
    try {
      await context.read<SessionController>().signInOwner(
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
    return AuthScaffold(
      title: 'دخول المسؤول',
      subtitle: 'هذه المنطقة مخصّصة لأصحاب الصلاحية فقط',
      badge: 'Owner',
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _username,
                label: 'اسم المستخدم',
                icon: Icons.admin_panel_settings_outlined,
                keyboardType: TextInputType.visiblePassword,
                textDirection: TextDirection.ltr,
                autofillHints: const [AutofillHints.username],
                validator: (v) => (v ?? '').trim().isEmpty
                    ? 'الرجاء إدخال اسم المستخدم'
                    : null,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _password,
                label: 'كلمة المرور',
                icon: Icons.lock_outline_rounded,
                isPassword: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                validator: Validators.loginPassword,
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 28),
              GradientButton(
                label: 'دخول لوحة التحكم',
                icon: Icons.shield_moon_rounded,
                gradient: AppColors.heroGradient,
                loading: _loading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
