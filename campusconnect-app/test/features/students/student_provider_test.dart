import 'package:campusconnect/features/students/domain/entities/student.dart';
import 'package:campusconnect/features/students/domain/repositories/student_repository.dart';
import 'package:campusconnect/features/students/presentation/providers/student_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeStudentRepository implements StudentRepository {
  bool failDelete = false;

  final student = Student(
    id: 1,
    name: 'Juan dela Cruz',
    email: 'juan@nemsu.edu.ph',
    course: 'BSCS',
    yearLevel: 2,
    createdAt: DateTime(2025, 1, 10),
  );

  @override
  Future<({List<Student> students, int total, int lastPage})> getStudents({
    int page = 1,
    String? search,
  }) async {
    return (students: [student], total: 1, lastPage: 1);
  }

  @override
  Future<Student> getStudent(int id) async => student;

  @override
  Future<Student> createStudent(Map<String, dynamic> data) async => student;

  @override
  Future<Student> updateStudent(int id, Map<String, dynamic> data) async {
    return student.copyWith(name: data['name'] as String? ?? student.name);
  }

  @override
  Future<void> deleteStudent(int id) async {
    if (failDelete) throw Exception('delete failed');
  }
}

void main() {
  test('StudentListNotifier loads the first page', () async {
    final repo = FakeStudentRepository();
    final container = ProviderContainer(overrides: [
      studentRepositoryProvider.overrideWithValue(repo),
    ]);
    addTearDown(container.dispose);

    container.listen(studentListProvider, (_, _) {});
    await _waitForLoad(container);

    final state = container.read(studentListProvider);
    expect(state.students.single.name, 'Juan dela Cruz');
    expect(state.total, 1);
    expect(state.isLoading, isFalse);
  });

  test('optimistic delete restores the student when the API fails', () async {
    final repo = FakeStudentRepository()..failDelete = true;
    final container = ProviderContainer(overrides: [
      studentRepositoryProvider.overrideWithValue(repo),
    ]);
    addTearDown(container.dispose);

    container.listen(studentListProvider, (_, _) {});
    await _waitForLoad(container);
    final notifier = container.read(studentListProvider.notifier);

    await expectLater(notifier.deleteStudent(1), throwsException);
    expect(container.read(studentListProvider).students.single.name, 'Juan dela Cruz');
  });
}

Future<void> _waitForLoad(ProviderContainer container) async {
  for (var i = 0; i < 10; i++) {
    await Future<void>.delayed(Duration.zero);
    if (!container.read(studentListProvider).isLoading &&
        container.read(studentListProvider).students.isNotEmpty) {
      return;
    }
  }
}
