import 'logger.dart';
import 'student.dart';

/// GradeBook 类 —— 课程成绩册
/// 步骤一：建模（增删查）；步骤二集合链统计；步骤三混入 Logger 获得日志能力
class GradeBook with Logger {
  final List<Student> _students = [];

  /// 添加学生：学号重复视为非法，抛 ArgumentError
  void add(Student student) {
    if (_students.any((s) => s.id == student.id)) {
      log('拒绝添加：学号 ${student.id} 重复'); // mixin 提供的日志能力
      throw ArgumentError('学号 ${student.id} 已存在，不能重复添加');
    }
    _students.add(student);
    log('添加学生 ${student.name}（${student.id}，${student.score}分）');
  }

  /// 按学号删除，返回是否删除成功
  bool removeById(String id) {
    final before = _students.length;
    _students.removeWhere((s) => s.id == id);
    final removed = _students.length < before;
    log(removed ? '删除学号 $id 成功' : '删除失败：学号 $id 不存在');
    return removed;
  }

  /// 按学号查找，找不到返回 null（体现 Dart 可空类型）
  Student? findById(String id) {
    for (final s in _students) {
      if (s.id == id) return s;
    }
    return null;
  }

  /// 只读视图：外部拿到的列表不可增删，保护内部数据
  List<Student> get students => List.unmodifiable(_students);

  int get length => _students.length;

  // ================= 步骤二：集合链统计 =================
  // 四个统计功能全部用 where/map/fold/reduce 等高阶方法组合实现，不手写循环

  /// 平均分：fold 汇总。空成绩册返回 0，避免除零
  double get average {
    if (_students.isEmpty) return 0;
    final total = _students.fold<int>(0, (sum, s) => sum + s.score);
    return total / _students.length;
  }

  /// 按 keyOf 取"最大"的学生（通用 maxBy）：reduce 两两比较。
  /// 空成绩册返回 null，体现可空类型
  Student? maxBy(num Function(Student s) keyOf) {
    if (_students.isEmpty) return null;
    return _students.reduce((a, b) => keyOf(a) >= keyOf(b) ? a : b);
  }

  /// 及格人数：where 筛选 + length。阈值可调，默认 60
  int countPassed({int threshold = 60}) =>
      _students.where((s) => s.score >= threshold).length;

  /// 按等级分组：fold 逐个归入 `Map<String, List<Student>>`
  Map<String, List<Student>> groupByGrade() {
    return _students.fold<Map<String, List<Student>>>(
      {},
      (groups, s) {
        (groups[s.grade] ??= []).add(s); // ??= 空合并赋值：组不存在则先建空列表
        return groups;
      },
    );
  }

  /// 自主实践（集合统计链）：一条链至少 5 个高阶方法组合。
  /// where(及格) → map(转等级字符串) → 扩展统计：展开逐级折叠。
  /// 这里实现"优秀率链"：where → map → fold，并返回各环节中间量便于讲解
  String statisticsChain() {
    final excellent = _students
        .where((s) => s.score >= 90) // ① where 筛选优秀
        .map((s) => s.name) // ② map 提取姓名
        .toList(); // ③ toList 固化结果
    final passRate = _students.isEmpty
        ? 0.0
        : _students
                .where((s) => s.isPassed) // ④ where 及格
                .length /
            _students.length;
    final scoreSummary = _students
        .map((s) => s.score) // ⑤ map 取分数
        .reduce((a, b) => a + b); // ⑥ reduce 求和
    return '优秀名单：${excellent.isEmpty ? "无" : excellent.join("、")}；'
        '及格率：${(passRate * 100).toStringAsFixed(1)}%；'
        '总分：$scoreSummary';
  }
}
