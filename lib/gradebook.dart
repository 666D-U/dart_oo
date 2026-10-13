import 'student.dart';

/// GradeBook 类 —— 课程成绩册
/// 步骤一：建模（增删查）；步骤二在此文件追加集合链统计功能
class GradeBook {
  final List<Student> _students = [];

  /// 添加学生：学号重复视为非法，抛 ArgumentError
  void add(Student student) {
    if (_students.any((s) => s.id == student.id)) {
      throw ArgumentError('学号 ${student.id} 已存在，不能重复添加');
    }
    _students.add(student);
  }

  /// 按学号删除，返回是否删除成功
  bool removeById(String id) {
    final before = _students.length;
    _students.removeWhere((s) => s.id == id);
    return _students.length < before;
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
}
