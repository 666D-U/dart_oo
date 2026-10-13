import 'package:dart_oo/gradebook.dart';
import 'package:dart_oo/student.dart';

/// dart_oo 案例入口：步骤一先验证建模（创建、fromJson、校验 setter）
void main() {
  final book = GradeBook();

  // 1. 普通构造 + 命名构造 fromJson 两种创建方式
  book.add(Student(id: 'S001', name: '刘悦', score: 92));
  book.add(Student.fromJson({'id': 'S002', 'name': '张三', 'score': 75}));
  book.add(Student.fromJson({'id': 'S003', 'name': '李四', 'score': 58}));
  book.add(Student.fromJson({'id': 'S004', 'name': '王五', 'score': 86}));

  print('=== 步骤一：建模验证 ===');
  print('成绩册人数：${book.length}');
  for (final s in book.students) {
    print(s); // 触发 toString
  }

  // 2. 校验 setter：非法分数被拒绝
  print('\n=== 校验 setter ===');
  final s1 = book.findById('S001')!;
  try {
    s1.score = 150;
  } catch (e) {
    print('捕获异常：$e');
  }
  print('尝试越界后分数仍为：${s1.score}');
  s1.score = 95; // 合法修改
  print('合法修改后：$s1');
}
