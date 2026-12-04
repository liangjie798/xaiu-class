/// 当前处于学期的哪个阶段，决定首页显示课表还是假期提示。
enum TermPhase {
  /// 尚未开学。
  beforeTerm,

  /// 正常教学周。
  inTerm,

  /// 学期结束。
  afterTerm,
}
