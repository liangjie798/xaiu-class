import '../model/semester.dart';

/// 学期配置的存储抽象。
abstract interface class SemesterRepository {
  Future<Semester?> load();

  Future<void> save(Semester semester);

  Future<void> clear();
}
