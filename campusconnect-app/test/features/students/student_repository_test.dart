import 'package:campusconnect/core/errors/app_exception.dart';
import 'package:campusconnect/features/students/data/datasources/student_local_ds.dart';
import 'package:campusconnect/features/students/data/datasources/student_remote_ds.dart';
import 'package:campusconnect/features/students/data/models/student_model.dart';
import 'package:campusconnect/features/students/data/repositories/student_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeRemote implements StudentRemoteDataSource {
  Object? error;
  int deleteCalls = 0;

  @override
  Future<Map<String, dynamic>> getStudents({int page = 1, String? search}) async {
    if (error != null) throw error!;
    return {
      'students': [fakeModel],
      'total': 1,
      'last_page': 1,
    };
  }

  @override
  Future<StudentModel> getStudent(int id) async => fakeModel;

  @override
  Future<StudentModel> createStudent(Map<String, dynamic> data) async => fakeModel;

  @override
  Future<StudentModel> updateStudent(int id, Map<String, dynamic> data) async => fakeModel;

  @override
  Future<void> deleteStudent(int id) async {
    deleteCalls++;
  }
}

class FakeLocal implements StudentLocalDataSource {
  List<StudentModel> cached = [];
  int cacheCalls = 0;
  int removeCalls = 0;

  @override
  Future<List<StudentModel>> getCachedStudents() async => cached;

  @override
  Future<void> cacheStudents(List<StudentModel> students) async {
    cacheCalls++;
    cached = students;
  }

  @override
  Future<void> putStudent(StudentModel student) async {}

  @override
  Future<void> removeStudent(int id) async {
    removeCalls++;
  }
}

final fakeModel = StudentModel(
  id: 1,
  name: 'Juan dela Cruz',
  email: 'juan@nemsu.edu.ph',
  course: 'BSCS',
  yearLevel: 2,
  createdAt: DateTime(2025, 1, 10),
);

void main() {
  late FakeRemote remote;
  late FakeLocal local;
  late StudentRepositoryImpl repo;

  setUp(() {
    remote = FakeRemote();
    local = FakeLocal();
    repo = StudentRepositoryImpl(remote: remote, local: local);
  });

  group('getStudents', () {
    test('returns students from remote and caches them', () async {
      final result = await repo.getStudents();
      expect(result.students.length, 1);
      expect(result.students.first.name, 'Juan dela Cruz');
      expect(local.cacheCalls, 1);
    });

    test('returns cached students when network fails', () async {
      remote.error = const NetworkException('No internet');
      local.cached = [fakeModel];
      final result = await repo.getStudents();
      expect(result.students.length, 1);
      expect(result.students.first.name, 'Juan dela Cruz');
    });

    test('rethrows NetworkException when cache is also empty', () async {
      remote.error = const NetworkException('No internet');
      expect(repo.getStudents(), throwsA(isA<NetworkException>()));
    });
  });

  group('deleteStudent', () {
    test('calls remote delete and removes from local cache', () async {
      await repo.deleteStudent(1);
      expect(remote.deleteCalls, 1);
      expect(local.removeCalls, 1);
    });
  });
}
