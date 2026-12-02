import 'package:hive_flutter/hive_flutter.dart';
import '../models/student_model.dart';

class StudentLocalDataSource {
  static const _boxName = 'students_cache';

  Future<Box<StudentModel>?> _box() async {
    if (!Hive.isAdapterRegistered(StudentModelAdapter().typeId)) return null;
    try {
      return Hive.isBoxOpen(_boxName)
          ? Hive.box<StudentModel>(_boxName)
          : await Hive.openBox<StudentModel>(_boxName);
    } catch (_) {
      return null;
    }
  }

  Future<List<StudentModel>> getCachedStudents() async {
    final box = await _box();
    if (box == null) return [];
    return box.values.toList();
  }

  Future<void> cacheStudents(List<StudentModel> students) async {
    final box = await _box();
    if (box == null) return;
    await box.clear();
    final map = {for (final student in students) student.id: student};
    await box.putAll(map);
  }

  Future<void> putStudent(StudentModel student) async {
    final box = await _box();
    if (box == null) return;
    await box.put(student.id, student);
  }

  Future<void> removeStudent(int id) async {
    final box = await _box();
    if (box == null) return;
    await box.delete(id);
  }
}
