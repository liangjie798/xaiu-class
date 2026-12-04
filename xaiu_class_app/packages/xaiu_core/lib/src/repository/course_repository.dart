import '../model/course.dart';

/// 课程存储的抽象。领域层只认这个接口，具体存哪儿由数据层决定。
abstract interface class CourseRepository {
  /// 读取全部课程（可能包含多个学期）。
  Future<List<Course>> loadAll();

  /// 整体覆盖写入。
  Future<void> saveAll(List<Course> courses);
}
