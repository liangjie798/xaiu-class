import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xaiu_core/xaiu_core.dart';

import 'infrastructure_providers.dart';

class SemesterNotifier extends AsyncNotifier<Semester?> {
  @override
  Future<Semester?> build() {
    return ref.watch(semesterRepositoryProvider).load();
  }

  Future<void> save(Semester semester) async {
    await ref.read(semesterRepositoryProvider).save(semester);
    state = AsyncData<Semester?>(semester);
  }

  Future<void> clear() async {
    await ref.read(semesterRepositoryProvider).clear();
    state = const AsyncData<Semester?>(null);
  }
}

final AsyncNotifierProvider<SemesterNotifier, Semester?> semesterProvider =
    AsyncNotifierProvider<SemesterNotifier, Semester?>(SemesterNotifier.new);

/// 学期时钟：所有周次推导的唯一入口。
final Provider<SemesterClock?> semesterClockProvider =
    Provider<SemesterClock?>((ref) {
  final semester = ref.watch(semesterProvider).valueOrNull;
  if (semester == null) {
    return null;
  }
  return SemesterClock(semester);
});
