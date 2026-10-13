/// Student 类 —— 课程成绩册的学生建模
/// 考点：私有字段封装、初始化列表、命名构造 fromJson、校验 setter
class Student {
  final String _id; // 学号，创建后不可变
  String _name; // 姓名
  int _score; // 分数 0~100

  /// 普通构造：使用初始化列表完成字段赋值（初始化列表在构造体之前执行）
  Student({
    required String id,
    required String name,
    required int score,
  })  : _id = id,
        _name = name,
        _score = score {
    if (name.trim().isEmpty) {
      throw ArgumentError('姓名不能为空白');
    }
    _checkScore(score);
  }

  /// 命名构造：从 JSON Map 反序列化创建学生
  /// 把本课知识点（命名构造、类型转换）串起来；类型不符会抛 TypeError
  Student.fromJson(Map<String, dynamic> json)
      : this(
          id: json['id'] as String,
          name: json['name'] as String,
          score: json['score'] as int,
        );

  // ---------- 校验逻辑 ----------

  static void _checkScore(int value) {
    if (value < 0 || value > 100) {
      throw ArgumentError('分数必须在 0~100 之间，收到 $value');
    }
  }

  // ---------- getter / 校验 setter（封装） ----------

  String get id => _id;
  String get name => _name;
  int get score => _score;

  set name(String value) {
    if (value.trim().isEmpty) {
      throw ArgumentError('姓名不能为空白');
    }
    _name = value;
  }

  set score(int value) {
    _checkScore(value); // 校验 setter：非法分数直接拒绝
    _score = value;
  }

  /// 及格判定（>=60 及格），供统计链使用
  bool get isPassed => _score >= 60;

  /// 等级：A(>=90) B(>=80) C(>=60) D(<60)，供 groupByGrade 使用
  String get grade {
    if (_score >= 90) return 'A';
    if (_score >= 80) return 'B';
    if (_score >= 60) return 'C';
    return 'D';
  }

  /// 序列化，与 fromJson 对应
  Map<String, dynamic> toJson() => {'id': _id, 'name': _name, 'score': _score};

  @override
  String toString() => 'Student($_id, $_name, $_score分, 等级${grade})';
}
