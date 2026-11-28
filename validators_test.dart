import 'package:flutter_test/flutter_test.dart';
import 'package:najm_al_dars/core/utils/validators.dart';

void main() {
  group('الاسم الكامل', () {
    test('يرفض الفارغ والمسافات', () {
      expect(Validators.fullName(''), isNotNull);
      expect(Validators.fullName('   '), isNotNull);
      expect(Validators.fullName(null), isNotNull);
    });
    test('يقبل اسمًا صحيحًا', () {
      expect(Validators.fullName('أحمد محمد'), isNull);
    });
    test('يوحّد المسافات', () {
      expect(Validators.normalizeName('  أحمد   محمد '), 'أحمد محمد');
    });
  });

  group('اسم المستخدم', () {
    test('يرفض الفارغ والقصير والطويل', () {
      expect(Validators.username(''), isNotNull);
      expect(Validators.username('ab'), isNotNull);
      expect(Validators.username('a' * 21), isNotNull);
    });
    test('يرفض الأحرف غير المسموحة', () {
      expect(Validators.username('أحمد'), isNotNull);
      expect(Validators.username('ahmed ali'), isNotNull);
      expect(Validators.username('1ahmed'), isNotNull);
      expect(Validators.username('ahmed@x'), isNotNull);
    });
    test('يقبل الصحيح ويحوّله لأحرف صغيرة', () {
      expect(Validators.username('Ahmed_2010'), isNull);
      expect(Validators.normalizeUsername('  Ahmed_2010 '), 'ahmed_2010');
    });
  });

  group('كلمة المرور', () {
    test('يرفض القصيرة والفارغة', () {
      expect(Validators.newPassword(''), isNotNull);
      expect(Validators.newPassword('12345'), isNotNull);
      expect(Validators.newPassword('      '), isNotNull);
    });
    test('يقبل 6 أحرف فأكثر', () {
      expect(Validators.newPassword('123456'), isNull);
    });
    test('التأكيد يجب أن يطابق', () {
      expect(Validators.confirmPassword('', 'abcdef'), isNotNull);
      expect(Validators.confirmPassword('abcdeg', 'abcdef'), isNotNull);
      expect(Validators.confirmPassword('abcdef', 'abcdef'), isNull);
    });
  });

  group('نص مطلوب', () {
    test('يرفض الفارغ والطويل', () {
      expect(Validators.requiredText(' ', 'العنوان'), isNotNull);
      expect(Validators.requiredText('abc', 'العنوان', max: 2), isNotNull);
      expect(Validators.requiredText('abc', 'العنوان'), isNull);
    });
  });
}
