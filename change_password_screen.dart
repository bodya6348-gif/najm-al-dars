import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/app_exception.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/feedback.dart';
import '../../services/auth_service.dart';

/// تغيير كلمة المرور بعد التحقق من الكلمة الحالية.
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_current.text == _new.text) {
      showAppSnack(context, 'كلمة المرور الجديدة مطابقة للحالية', error: true);
      return;
    }
    setState(() => _loading = true);
    try {
      await context.read<AuthService>().changePassword(
            currentPassword: _current.text,
            newPassword: _new.text,
          );
      if (!mounted) return;
      showAppSnack(context, 'تم تغيير كلمة المرور بنجاح');
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      showAppSnack(context, AppException.from(e).message, error: true);
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تغيير كلمة المرور')),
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
                  AppTextField(
                    controller: _current,
                    label: 'كلمة المرور الحالية',
                    icon: Icons.lock_outline_rounded,
                    isPassword: true,
                    validator: Validators.loginPassword,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _new,
                    label: 'كلمة المرور الجديدة',
                    icon: Icons.lock_open_rounded,
                    isPassword: true,
                    validator: Validators.newPassword,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _confirm,
                    label: 'تأكيد كلمة المرور الجديدة',
                    icon: Icons.lock_reset_rounded,
                    isPassword: true,
                    textInputAction: TextInputAction.done,
                    validator: (v) => Validators.confirmPassword(v, _new.text),
                    onSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: 28),
                  GradientButton(
                    label: 'حفظ كلمة المرور',
                    icon: Icons.save_rounded,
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
