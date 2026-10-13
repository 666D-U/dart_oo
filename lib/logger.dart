/// 步骤三：两个 mixin，用于演示 with 混入与"同名方法覆盖顺序"
///
/// 【检查点口头解释要点】
/// with 后面多个 mixin 存在同名方法时，**写在后面的覆盖前面的**：
/// class Demo with Logger, Audit 调用 log() 执行的是 Audit 的实现。
/// 原因：Dart 线性化 mixin 顺序为从左到右依次"叠加"，后混入的层在更上层。
mixin Logger {
  final List<String> logs = [];

  void log(String message) {
    final line = '[LOG] $message';
    logs.add(line);
    print(line);
  }
}

/// 与 Logger 故意同名方法 log，用于验证 with 顺序覆盖
mixin Audit {
  final List<String> auditLogs = [];

  void log(String message) {
    final line = '[AUDIT] $message';
    auditLogs.add(line);
    print(line);
  }
}
