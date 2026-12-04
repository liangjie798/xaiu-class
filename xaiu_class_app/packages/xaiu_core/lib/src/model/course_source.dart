/// 课程数据的来源，决定能否在应用内直接编辑。
enum CourseSource {
  /// 来自教务系统，只读（要改请去教务改）。
  edu,

  /// 来自文件导入，只读。
  file,

  /// 用户手动添加，可编辑可删除。
  manual,

  /// 首次启动的示例数据，可一键清除。
  sample;

  static CourseSource parse(String? raw) {
    for (final value in CourseSource.values) {
      if (value.name == raw) {
        return value;
      }
    }
    return CourseSource.manual;
  }

  bool get isEditable => this == CourseSource.manual;

  String get label {
    switch (this) {
      case CourseSource.edu:
        return '来自教务';
      case CourseSource.file:
        return '文件导入';
      case CourseSource.manual:
        return '手动添加';
      case CourseSource.sample:
        return '示例课程';
    }
  }
}
