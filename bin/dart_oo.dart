import 'package:dart_oo/gradebook.dart';
import 'package:dart_oo/logger.dart';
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

  // 3. 集合链统计
  print('\n=== 步骤二：集合链统计 ===');
  print('平均分：${book.average.toStringAsFixed(2)}');
  print('最高分学生：${book.maxBy((s) => s.score)}');
  print('及格人数：${book.countPassed()}（阈值默认60）');
  print('90分以上人数：${book.countPassed(threshold: 90)}');

  final groups = book.groupByGrade();
  print('按等级分组：');
  for (final entry in groups.entries) {
    final names = entry.value.map((s) => s.name).join('、');
    print('  等级 ${entry.key}（${entry.value.length}人）：$names');
  }

  // 4. 五链统计链（自主实践）
  print('\n=== 集合统计链（where/map/toList/fold/reduce 组合） ===');
  print(book.statisticsChain());

  // 5. mixin 与 with 顺序（步骤三）
  print('\n=== 步骤三：Logger mixin 日志能力 ===');
  print('GradeBook 内部已混入 Logger，日志记录：');
  for (final line in book.logs) {
    print('  $line');
  }

  print('\n=== with 顺序对同名方法的影响 ===');
  final demo = OrderDemo();
  demo.log('一条消息');
  print('Logger.logs = ${demo.logs}（空，被覆盖）');
  print('Audit.auditLogs = ${demo.auditLogs}');
  print('结论：with Logger, Audit 时后混入的 Audit 覆盖同名 log()');
}

/// 演示类：Logger 与 Audit 均有 log 方法，验证覆盖顺序
class OrderDemo with Logger, Audit {}
