/// 西安外事学院课表应用的领域层。
///
/// 这一层不依赖 Flutter，也不做任何 IO，因此可以在纯 Dart 环境里跑单元测试。
library;

export 'src/clock/semester_clock.dart';
export 'src/layout/day_layout.dart';
export 'src/model/course.dart';
export 'src/model/course_block.dart';
export 'src/model/course_source.dart';
export 'src/model/next_class.dart';
export 'src/model/schedule.dart';
export 'src/model/schedule_library.dart';
export 'src/model/semester.dart';
export 'src/model/term_phase.dart';
export 'src/parser/period_parser.dart';
export 'src/parser/week_parser.dart';
export 'src/repository/course_repository.dart';
export 'src/repository/semester_repository.dart';
export 'src/util/fingerprint.dart';
export 'src/util/week_label.dart';
