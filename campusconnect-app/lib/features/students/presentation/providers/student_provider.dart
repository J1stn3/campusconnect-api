import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/student_repository_impl.dart';
import '../../domain/entities/student.dart';
import '../../domain/repositories/student_repository.dart';
import '../../domain/usecases/create_student_usecase.dart';
import '../../domain/usecases/delete_student_usecase.dart';
import '../../domain/usecases/get_students_usecase.dart';
import '../../domain/usecases/update_student_usecase.dart';

final studentRepositoryProvider = Provider<StudentRepository>((ref) {
  return StudentRepositoryImpl();
});

final getStudentsUseCaseProvider = Provider(
  (ref) => GetStudentsUseCase(ref.watch(studentRepositoryProvider)),
);

final createStudentUseCaseProvider = Provider(
  (ref) => CreateStudentUseCase(ref.watch(studentRepositoryProvider)),
);

final updateStudentUseCaseProvider = Provider(
  (ref) => UpdateStudentUseCase(ref.watch(studentRepositoryProvider)),
);

final deleteStudentUseCaseProvider = Provider(
  (ref) => DeleteStudentUseCase(ref.watch(studentRepositoryProvider)),
);

final studentSearchProvider = StateProvider<String>((ref) => '');

class StudentListState {
  final List<Student> students;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;
  final int currentPage;
  final int lastPage;
  final int total;

  const StudentListState({
    this.students = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
    this.currentPage = 1,
    this.lastPage = 1,
    this.total = 0,
  });

  bool get hasMore => currentPage < lastPage;

  StudentListState copyWith({
    List<Student>? students,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
    int? currentPage,
    int? lastPage,
    int? total,
  }) =>
      StudentListState(
        students: students ?? this.students,
        isLoading: isLoading ?? this.isLoading,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        error: error,
        currentPage: currentPage ?? this.currentPage,
        lastPage: lastPage ?? this.lastPage,
        total: total ?? this.total,
      );
}

class StudentListNotifier extends AutoDisposeNotifier<StudentListState> {
  int _requestId = 0;

  @override
  StudentListState build() {
    Future.microtask(() => fetchStudents());
    return const StudentListState(isLoading: true);
  }

  GetStudentsUseCase get _getStudents => ref.read(getStudentsUseCaseProvider);
  CreateStudentUseCase get _createStudent => ref.read(createStudentUseCaseProvider);
  UpdateStudentUseCase get _updateStudent => ref.read(updateStudentUseCaseProvider);
  DeleteStudentUseCase get _deleteStudent => ref.read(deleteStudentUseCaseProvider);

  Future<void> fetchStudents({String? search}) async {
    final requestId = ++_requestId;
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _getStudents(page: 1, search: search);
      if (requestId != _requestId) return;
      state = state.copyWith(
        students: result.students,
        isLoading: false,
        currentPage: 1,
        lastPage: result.lastPage,
        total: result.total,
      );
    } catch (e) {
      if (requestId != _requestId) return;
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMore || state.isLoadingMore) return;
    final requestId = _requestId;
    final search = ref.read(studentSearchProvider);
    final nextPage = state.currentPage + 1;
    state = state.copyWith(isLoadingMore: true);
    try {
      final result = await _getStudents(page: nextPage, search: search);
      if (requestId != _requestId) return;
      state = state.copyWith(
        students: [...state.students, ...result.students],
        isLoadingMore: false,
        currentPage: nextPage,
        lastPage: result.lastPage,
        total: result.total,
      );
    } catch (e) {
      if (requestId != _requestId) return;
      state = state.copyWith(isLoadingMore: false, error: e.toString());
    }
  }

  Future<void> createStudent(Map<String, dynamic> data) async {
    final student = await _createStudent(data);
    final search = ref.read(studentSearchProvider).trim();
    if (search.isNotEmpty) {
      await fetchStudents(search: search);
      return;
    }
    state = state.copyWith(
      students: [student, ...state.students],
      total: state.total + 1,
    );
  }

  Future<void> updateStudent(int id, Map<String, dynamic> data) async {
    final updated = await _updateStudent(id, data);
    state = state.copyWith(
      students: state.students.map((student) => student.id == id ? updated : student).toList(),
    );
  }

  Future<void> deleteStudent(int id) async {
    final previous = state.students;
    final previousTotal = state.total;
    state = state.copyWith(
      students: state.students.where((student) => student.id != id).toList(),
      total: state.total > 0 ? state.total - 1 : 0,
    );
    try {
      await _deleteStudent(id);
    } catch (e) {
      state = state.copyWith(students: previous, total: previousTotal, error: e.toString());
      rethrow;
    }
  }
}

final studentListProvider = AutoDisposeNotifierProvider<StudentListNotifier, StudentListState>(
  StudentListNotifier.new,
);
