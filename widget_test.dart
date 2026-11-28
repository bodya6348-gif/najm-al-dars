import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:najm_al_dars/core/widgets/common.dart';

Widget _wrap(Widget child) => MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(body: Center(child: child)),
      ),
    );

void main() {
  testWidgets('الزر الرئيسي ينفّذ الأمر عند الضغط', (tester) async {
    var pressed = 0;
    await tester.pumpWidget(_wrap(
      GradientButton(label: 'دخول', onPressed: () => pressed++),
    ));
    await tester.tap(find.text('دخول'));
    await tester.pumpAndSettle();
    expect(pressed, 1);
  });

  testWidgets('الزر لا يستجيب أثناء التحميل', (tester) async {
    var pressed = 0;
    await tester.pumpWidget(_wrap(
      GradientButton(label: 'دخول', loading: true, onPressed: () => pressed++),
    ));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(GradientButton));
    await tester.pump(const Duration(milliseconds: 300));
    expect(pressed, 0);
  });

  testWidgets('زر إظهار كلمة المرور يعمل', (tester) async {
    final controller = TextEditingController(text: 'secret');
    await tester.pumpWidget(_wrap(
      AppTextField(
        controller: controller,
        label: 'كلمة المرور',
        icon: Icons.lock,
        isPassword: true,
      ),
    ));
    EditableText field() => tester.widget(find.byType(EditableText));
    expect(field().obscureText, isTrue);
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();
    expect(field().obscureText, isFalse);
  });
}
