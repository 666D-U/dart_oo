# 进度报告三（第3课·Dart 语言基础二：面向对象与集合）

## 一、任务理解

本次作业要用 Dart 类完成"课程成绩册"建模并实现统计功能，核心四件事：
1. **建模**：`lib` 下写 Student 类（字段封装、命名构造 fromJson、校验 setter）与 GradeBook 类（增删查）；
2. **统计**：average / maxBy / countPassed / groupByGrade 四个统计功能，全部用集合链（where/map/fold/reduce 等高阶方法）实现，不手写 for 循环；
3. **mixin 与测试**：Logger 混入 GradeBook，test/ 下写至少 2 个测试用例覆盖正常与异常路径，`dart test` 全绿；
4. **三次提交**：建模 → 统计 → mixin+测试，每步一次规范提交并推送 GitHub。

**验收标准（检查点）**：`dart run` 统计输出正确；`dart test` 全绿；能口头解释 with 顺序对同名方法的影响（后混入的覆盖先混入的）。

## 二、环境与工具

| 项目 | 版本/说明 |
|---|---|
| 操作系统 | Windows 11 25H2 |
| Dart SDK | 3.13.4 stable（C:\flutter\bin，随第1课 Flutter 3.47.5 安装） |
| 工程模板 | `dart create dart_oo`（console 模板，lints/recommended 规则集） |
| 运行目标 | 本机命令行（dart run / dart test） |
| AI 工具 | TraeCode（Trae 内置 AI 编码助手） |
| 版本控制 | Git（main 分支）+ GitHub 私有仓库 666D-U/dart_oo |

## 三、过程记录（时间线）

1. `dart create dart_oo` 创建工程；删除样板 `lib/dart_oo.dart`（保留 test 样板——后来证明是个坑）。
2. 编写 `lib/student.dart`：私有字段 + 初始化列表构造 + 命名构造 `Student.fromJson` + 校验 setter（score 越界抛 ArgumentError）+ isPassed/grade 派生 getter + toJson。
3. 编写 `lib/gradebook.dart` 基础版：add（学号查重）/removeById/findById（找不到返回 null）/students 只读视图。
4. `dart run` 验证建模输出 → **首次提交 6377f9a（步骤一）**。
5. GradeBook 追加四个统计：average（fold）、maxBy（reduce）、countPassed（where+length）、groupByGrade（fold+??=），另加自主实践的 5 链统计 statisticsChain。
6. 首次 analyze 出 3 条 info → 逐一修复（见问题记录）→ No issues found → **第二次提交 7073694（步骤二）**。
7. 编写 `lib/logger.dart`：Logger 与 Audit 两个 mixin（故意同名 log 方法，用于验证 with 顺序）；GradeBook 改为 `class GradeBook with Logger`，add/removeById 内调用 log。
8. 编写 `test/student_test.dart`（4 用例）与 `test/gradebook_test.dart`（5 用例），覆盖正常与异常路径。
9. `dart test` 首跑报 uri_does_not_exist——样板测试引用了已删除的样板库，删除 `test/dart_oo_test.dart` 后重跑全绿。
10. bin 入口补 with 顺序演示 → **第三次提交 08c6352（步骤三）**；截图存档 117/118/119 → 推送 GitHub。

## 四、关键代码（统计链与 mixin 改造前后对照）

### 代码段1：集合链统计（AI 协助起草，本人逐行核对 + dart run 数据验证）

```dart
/// 平均分：fold 汇总。空成绩册返回 0，避免除零
double get average {
  if (_students.isEmpty) return 0;
  final total = _students.fold<int>(0, (sum, s) => sum + s.score);
  return total / _students.length;
}

/// 按 keyOf 取"最大"的学生（通用 maxBy）：reduce 两两比较
Student? maxBy(num Function(Student s) keyOf) {
  if (_students.isEmpty) return null;          // 空表返回 null，可空类型
  return _students.reduce((a, b) => keyOf(a) >= keyOf(b) ? a : b);
}

/// 及格人数：where 筛选 + length，阈值可调
int countPassed({int threshold = 60}) =>
    _students.where((s) => s.score >= threshold).length;

/// 按等级分组：fold 逐个归入 `Map<String, List<Student>>`
Map<String, List<Student>> groupByGrade() {
  return _students.fold<Map<String, List<Student>>>(
    {},
    (groups, s) {
      (groups[s.grade] ??= []).add(s); // ??= 空合并赋值：组不存在先建空列表
      return groups;
    },
  );
}
```

逐行要点：average 用 `fold<int>(0, ...)` 显式指定累积类型避免 int/double 歧义；maxBy 用 reduce 两两比较所以必须先判空（reduce 空表抛异常）；countPassed 是最典型的"where 链"；groupByGrade 的 `groups[s.grade] ??= []` 一行完成"不存在就初始化再取用"。验证：4 名学生 92/75/58/86 → 平均 77.75、及格 3 人、90+ 1 人、A/B/C/D 各 1 人，与 dart run 输出一致。

### 代码段2：五链统计（自主实践③：≥5 个链式方法组合）

```dart
String statisticsChain() {
  final excellent = _students
      .where((s) => s.score >= 90)   // ① where 筛选优秀
      .map((s) => s.name)            // ② map 提取姓名
      .toList();                     // ③ toList 固化结果
  final passRate = _students.isEmpty
      ? 0.0
      : _students.where((s) => s.isPassed).length / _students.length; // ④ where
  final scoreSummary = _students.map((s) => s.score)                  // ⑤ map
      .reduce((a, b) => a + b);                                       // ⑥ reduce
  return '优秀名单：${excellent.isEmpty ? "无" : excellent.join("、")}；'
      '及格率：${(passRate * 100).toStringAsFixed(1)}%；总分：$scoreSummary';
}
```

一条语句串联 where → map → toList → join 与 where → length、map → reduce 共 6 个高阶方法。验证输出：`优秀名单：刘悦；及格率：75.0%；总分：314`。

### 代码段3：mixin 改造前后对照（自主实践②）

**改造前（若用继承提供日志——反例设计）：**

```dart
class BaseLogger {
  void log(String message) => print('[LOG] $message');
}

class GradeBook extends BaseLogger {   // 日志能力靠"是一种"继承
  void add(Student student) {
    _students.add(student);
    log('添加学生 ${student.name}');
  }
}
```

**改造后（mixin 混入——实际采用）：**

```dart
mixin Logger {
  final List<String> logs = [];        // mixin 可以携带字段/状态
  void log(String message) {
    final line = '[LOG] $message';
    logs.add(line);
    print(line);
  }
}

class GradeBook with Logger {          // 日志能力是"有一套日志行为"
  void add(Student student) {
    ...
    log('添加学生 ${student.name}（${student.id}，${student.score}分）');
  }
}
```

**改造理由**：日志不是 GradeBook 的"是什么"（is-a），而是"附加能力"（can-do），用继承会占用唯一的 extends 名额、还会把无关的基类耦合进类型层级；mixin 把行为按能力切片组合，GradeBook 需要什么就 with 什么，未来再加审计只需 `with Logger, Audit`。mixins 还能携带状态（logs 列表），功能与继承完全等价而耦合更低。

### 代码段4：with 顺序验证（检查点口头解释的代码证据）

```dart
mixin Logger { /* log -> '[LOG]' */ }
mixin Audit  { /* log -> '[AUDIT]' */ }

class OrderDemo with Logger, Audit {}   // 两个 mixin 有同名 log

// 调用结果：demo.log('x') 输出 [AUDIT]，Logger 的 logs 为空
// 结论：同名方法，写在 with 后面的覆盖前面的
```

口头解释：Dart 对 `with A, B` 的解析顺序是从左到右逐层"叠加"，相当于 A 先垫底、B 盖在上面，所以查找方法时先命中 B（Audit）的实现。**同名方法冲突时，最后混入的胜出**。测试 `with 顺序：同名 log 方法，后混入的 Audit 覆盖先混入的 Logger` 已把该行为固化为断言。

## 五、检查点结果

| 检查点 | 结果 | 证据 |
|---|---|---|
| dart run 统计输出正确 | ✅ | 截图 117：平均分 77.75（(92+75+58+86)/4 手算一致）、最高分刘悦、及格 3 人、A/B/C/D 分组各 1 人、统计链"优秀名单：刘悦；及格率：75.0%；总分：314" |
| dart test 全绿 | ✅ | 截图 118：`00:00 +9: All tests passed!`（9 个用例：Student 4 个 + GradeBook 5 个），同图 dart analyze 为 No issues found! |
| 能口头解释 with 顺序 | ✅ | 同名方法后混入者覆盖先混入者；截图 117 底部演示 `[AUDIT]` 生效、`Logger.logs = []` 为空；并用单元测试断言固化 |

## 六、问题与调试（真实记录 3 条）

### 问题1（类型相关）：fromJson 的 score 传 String 抛 TypeError
- **现象**：`Student.fromJson({'score': '86'})` 运行时抛 `TypeError`（type 'String' is not a subtype of type 'int'）。
- **定位**：fromJson 里 `json['score'] as int` 是强转，Map 从 JSON 解析来时数字类型不受控，`as` 只做检查不转换。
- **解决**：测试里把该行为固化为异常路径用例 `throwsA(isA<TypeError>())`——明确"fromJson 对类型有契约，错型快速失败"；若要宽容可改 `int.tryParse('${json['score']}') ?? 0`，但会掩盖脏数据，教学工程选择严格版。
- **验证**：dart test 用例通过（+7 那条）。

### 问题2（空安全相关）：dart test 报 uri_does_not_exist 导致一个测试加载失败
- **现象**：`00:00 +9 -1: Some tests failed`，报 `Target of URI doesn't exist: 'package:dart_oo/dart_oo.dart'`。
- **定位**：步骤一删除了 dart create 的样板 `lib/dart_oo.dart`，但样板测试 `test/dart_oo_test.dart` 还在引用它。
- **解决**：删除样板测试文件，保留自己写的两个测试文件。
- **验证**：重跑 `00:00 +9: All tests passed!`。教训：删库文件要同步 grep 引用它的测试。

### 问题3（lint）：analyze 出 3 条 info
- **现象**：`unintended_html_in_doc_comment`（文档注释里的 `Map<String, List<...>>` 被当 HTML）、`prefer_initializing_formals`、`unnecessary_brace_in_string_interps`。
- **解决**：第一条给注释里的泛型加反引号；第二条在 analysis_options.yaml 显式关闭并在注释里写明理由——私有字段 `_id` 无法以 initializing formal 用作命名参数（`this._id` 对库外不可见），封装设计与该 lint 天然冲突；第三条 `${grade}` 改 `$grade`。
- **验证**：analyze → No issues found!

## 七、AI 使用记录（TraeCode 使用清单）

| 环节 | 提示词/指令摘要 | AI 输出 | 本人验证方式 |
|---|---|---|---|
| 工程创建 | "dart create dart_oo" | 执行创建命令 | 查看 bin/lib/test 目录结构 |
| Student 建模 | "写 Student 类：私有字段、初始化列表、命名构造 fromJson、校验 setter" | student.dart | 逐行读懂；dart run 验证越界赋值被拦截且原值不变 |
| 统计链 | "四个统计全部用集合链实现，不写 for 循环" | gradebook.dart 统计段 | 用 92/75/58/86 手算平均值 77.75、及格 3 人与输出比对 |
| mixin 设计 | "Logger 混入 GradeBook；再写一个同名方法的 mixin 验证 with 顺序" | logger.dart + 演示代码 | dart run 输出 [AUDIT] 生效、[LOG] 未调用；测试断言固化 |
| 单元测试 | "两份测试各覆盖正常与异常路径，含 TypeError 用例" | 两个 test 文件 | dart test 全绿；故意验证重复学号、越界分数、错型 score 三类异常 |
| lint 修复 | 原样回贴 analyze 的 3 条 info | 三处修改建议+关闭 lint 的理由 | 重跑 analyze 确认 No issues found |
| 本报告 | "撰写进度报告三" | 报告初稿 | 对照课件逐项自查，事实均来自本机真实输出 |

**AI 使用边界**：AI 负责按我的设计要求起草代码与文档；我负责逐行理解、设计取舍（如"校验放构造函数"“空表返回 null 而不是抛异常"）、用 dart run/test 把每个行为跑出来眼见为实。以上 AI 参与处均已标注，未标注处为本人手写。

## 八、证据截图

1. **117-dart-oo-run.png**：`dart run` 完整输出——建模验证、校验 setter 拦截 150 分、四个统计结果、A/B/C/D 分组、五链统计、Logger 日志、with 顺序演示，全部符合预期。
2. **118-dart-oo-test.png**：`dart analyze` 输出 No issues found! + `dart test` 输出 `00:00 +9: All tests passed!`（9 用例全绿，含正常与异常路径）。
3. **119-dart-oo-gitlog.png**：`git log --oneline` 三次提交记录（6377f9a 建模 / 7073694 统计 / 08c6352 mixin+测试）。

## 九、自评（对照作业要求逐项自查）

### 案例复现（dart_oo 三步三次提交）

| 要求 | 自查 | 状态 |
|---|---|---|
| 步骤一：dart create + lib 下 Student/GradeBook + 首次提交 | `6377f9a` | ✅ |
| 步骤二：average/maxBy/countPassed/groupByGrade 全集合链 + 第二次提交 | `7073694`，四功能零手写循环 | ✅ |
| 步骤三：Logger 混入 + test≥2 用例 + dart test 全绿 + 第三次提交 | `08c6352`，实际 9 用例 | ✅ |
| 检查点：dart run 输出正确 | 截图 117 | ✅ |
| 检查点：dart test 全绿 | 截图 118 | ✅ |
| 检查点：口头解释 with 顺序 | 代码段4 + 测试断言 | ✅ |

### 自主实践（5 项）

| 序 | 任务 | 自查 | 状态 |
|---|---|---|---|
| 1 | 类设计合理性（字段封装/命名构造/校验 setter） | Student 私有字段+_id 不可变+fromJson+score/name 校验 setter 齐全 | ✅ |
| 2 | mixin 改造（替代一层继承并说明理由） | 代码段3 前后对照+改造理由 | ✅ |
| 3 | 集合统计链（≥5 个链式方法） | statisticsChain 共 6 个高阶方法组合 | ✅ |
| 4 | 单元测试（≥2 用例覆盖正常与异常） | 9 用例：正常 3 + 异常 5 + mixin 顺序 1 | ✅ |
| 5 | AI 使用标注 | 第七节清单逐条标注+验证方式 | ✅ |

**总体完成度约 95%**。不足：group by 后的组内未做排序，输出顺序依赖插入序；推送时 GitHub 节点一度不可用，依赖用户侧代理选择。

## 十、一句话收获与下一步计划

**一句话收获**：mixin 不是"多重继承的补丁"，而是把行为按能力切片的组合器——类描述"是什么"，mixin 描述"会什么"，同名冲突时 with 越靠后越优先。

**遗留问题**：① GitHub 推送当日节点不通，报告完成后需择机补推（见 git log 截图仅含本地三次提交）；② groupByGrade 组内可按分数降序增强可读性。

**下次课预习要点**：① Flutter 第一个 Widget：StatelessWidget/StatefulWidget 的区别与 setState 时机；② Widget 树、Element 树、RenderObject 三棵树的关系；③ 常用基础 Widget（Container/Row/Column/Text/Image）与布局约束（constraints 向下、尺寸向上）；④ 把本课 Student/GradeBook 类用到界面数据绑定上，体会"Widget 是类"这句话。
