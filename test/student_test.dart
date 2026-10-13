import 'package:dart_oo/student.dart';
import 'package:test/test.dart';

/// Student 类单元测试：覆盖正常路径与异常路径
void main() {
  group('Student 正常路径', () {
    test('普通构造：字段读写正确，isPassed/grade 判定正确', () {
      final s = Student(id: 'S001', name: '刘悦', score: 92);
      expect(s.id, 'S001');
      expect(s.name, '刘悦');
      expect(s.score, 92);
      expect(s.isPassed, isTrue);
      expect(s.grade, 'A');
    });

    test('命名构造 fromJson：Map 反序列化成功，toJson 往返一致', () {
      final s = Student.fromJson({'id': 'S002', 'name': '张三', 'score': 75});
      expect(s.id, 'S002');
      expect(s.score, 75);
      expect(s.grade, 'C');
      expect(s.toJson(), {'id': 'S002', 'name': '张三', 'score': 75});
    });
  });

  group('Student 异常路径', () {
    test('校验 setter：score 越界抛 ArgumentError 且原值不变', () {
      final s = Student(id: 'S003', name: '李四', score: 58);
      expect(() => s.score = 150, throwsArgumentError);
      expect(() => s.score = -1, throwsArgumentError);
      expect(s.score, 58, reason: '非法赋值后原分数应保持不变');
    });

    test('fromJson 类型错误：score 传 String 抛 TypeError（类型相关真实错误）', () {
      expect(
        () => Student.fromJson({'id': 'S004', 'name': '王五', 'score': '86'}),
        throwsA(isA<TypeError>()),
      );
    });
  });
}
