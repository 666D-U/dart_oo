import 'package:dart_oo/gradebook.dart';
import 'package:dart_oo/logger.dart';
import 'package:dart_oo/student.dart';
import 'package:test/test.dart';

/// GradeBook 单元测试：统计链 + mixin 顺序 + 异常路径
void main() {
  GradeBook buildBook() {
    final book = GradeBook();
    book.add(Student(id: 'S001', name: '刘悦', score: 92));
    book.add(Student(id: 'S002', name: '张三', score: 75));
    book.add(Student(id: 'S003', name: '李四', score: 58));
    book.add(Student(id: 'S004', name: '王五', score: 86));
    return book;
  }

  group('GradeBook 统计（集合链）', () {
    test('average/countPassed/maxBy 结果正确', () {
      final book = buildBook();
      expect(book.average, closeTo(77.75, 0.001)); // (92+75+58+86)/4
      expect(book.countPassed(), 3);
      expect(book.countPassed(threshold: 90), 1);
      expect(book.maxBy((s) => s.score)!.name, '刘悦');
    });

    test('groupByGrade 按 A/B/C/D 分组正确', () {
      final book = buildBook();
      final groups = book.groupByGrade();
      expect(groups['A']!.map((s) => s.name), ['刘悦']);
      expect(groups['B']!.map((s) => s.name), ['王五']);
      expect(groups['C']!.map((s) => s.name), ['张三']);
      expect(groups['D']!.map((s) => s.name), ['李四']);
      expect(groups.length, 4);
    });

    test('空成绩册：average 为 0，maxBy 返回 null（可空类型）', () {
      final book = GradeBook();
      expect(book.average, 0);
      expect(book.maxBy((s) => s.score), isNull);
    });
  });

  group('GradeBook 异常路径与 mixin', () {
    test('重复学号添加抛 ArgumentError', () {
      final book = buildBook();
      expect(
        () => book.add(Student(id: 'S001', name: '赵六', score: 70)),
        throwsArgumentError,
      );
    });

    test('with 顺序：同名 log 方法，后混入的 Audit 覆盖先混入的 Logger', () {
      final demo = DemoOrder();
      demo.log('消息'); // 应执行 Audit 的实现
      expect(demo.auditLogs, contains('[AUDIT] 消息'));
      expect(demo.logs, isEmpty, reason: 'Logger 的 log 不应被调用（被覆盖）');
    });
  });
}

/// 测试专用：演示 with 顺序对同名方法的影响
class DemoOrder with Logger, Audit {}
