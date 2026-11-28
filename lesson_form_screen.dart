import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_exception.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/feedback.dart';
import '../../models/category.dart';
import '../../models/lesson.dart';
import '../../services/data_service.dart';

/// إضافة درس جديد أو تعديل درس موجود.
class LessonFormScreen extends StatefulWidget {
  const LessonFormScreen({super.key, this.lesson});

  final Lesson? lesson;

  @override
  State<LessonFormScreen> createState() => _LessonFormScreenState();
}

class _LessonFormScreenState extends State<LessonFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title =
      TextEditingController(text: widget.lesson?.title ?? '');
  late final TextEditingController _content =
      TextEditingController(text: widget.lesson?.content ?? '');
  late String? _categoryId = widget.lesson?.categoryId;
  bool _saving = false;

  bool get _isEdit => widget.lesson != null;

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final data = context.read<DataService>();
    try {
      if (_isEdit) {
        await data.updateLesson(
          id: widget.lesson!.id,
          title: _title.text,
          content: _content.text,
          categoryId: _categoryId!,
        );
      } else {
        await data.addLesson(
          title: _title.text,
          content: _content.text,
          categoryId: _categoryId!,
        );
      }
      if (!mounted) return;
      showAppSnack(context, _isEdit ? 'تم حفظ التعديلات' : 'تمت إضافة الدرس');
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      showAppSnack(context, AppException.from(e).message, error: true);
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<List<LessonCategory>?>();
    final cats = categories ?? const <LessonCategory>[];
    final validSelection =
        cats.any((c) => c.id == _categoryId) ? _categoryId : null;

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'تعديل الدرس' : 'درس جديد')),
      body: categories == null
          ? const CenteredLoader()
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ResponsiveCenter(
                  maxWidth: 760,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DropdownButtonFormField<String>(
                          // يعاد بناء الحقل إذا حُذف القسم المختار أثناء التعديل.
                          key: ValueKey(validSelection),
                          initialValue: validSelection,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'القسم (المادة / الصف)',
                            prefixIcon: Icon(Icons.folder_outlined),
                          ),
                          items: cats
                              .map((c) => DropdownMenuItem(
                                    value: c.id,
                                    child: Text(c.name),
                                  ))
                              .toList(),
                          onChanged: (v) => setState(() => _categoryId = v),
                          validator: (v) =>
                              v == null ? 'الرجاء اختيار القسم' : null,
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          controller: _title,
                          label: 'عنوان الدرس',
                          icon: Icons.title_rounded,
                          validator: (v) => Validators.requiredText(
                              v, 'عنوان الدرس',
                              max: 120),
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          controller: _content,
                          label: 'نص الدرس',
                          icon: Icons.notes_rounded,
                          keyboardType: TextInputType.multiline,
                          textInputAction: TextInputAction.newline,
                          minLines: 8,
                          maxLines: 20,
                          validator: (v) => Validators.requiredText(
                              v, 'نص الدرس',
                              max: 20000),
                        ),
                        const SizedBox(height: 28),
                        GradientButton(
                          label: _isEdit ? 'حفظ التعديلات' : 'إضافة الدرس',
                          icon: Icons.save_rounded,
                          gradient: AppColors.goldGradient,
                          foreground: AppColors.navyDeep,
                          loading: _saving,
                          onPressed: _save,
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
