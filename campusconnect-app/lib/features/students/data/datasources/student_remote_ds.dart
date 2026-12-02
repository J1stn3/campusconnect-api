import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../models/student_model.dart';

class StudentRemoteDataSource {
  final Dio _dio;

  StudentRemoteDataSource({Dio? dio}) : _dio = dio ?? DioClient().dio;

  Future<Map<String, dynamic>> getStudents({int page = 1, String? search}) async {
    try {
      final response = await _dio.get(
        ApiConstants.students,
        queryParameters: {
          'page': page,
          'per_page': ApiConstants.defaultPerPage,
          if (search != null && search.isNotEmpty) 'search': search,
        },
      );
      final data = Map<String, dynamic>.from(response.data as Map);
      final meta = data['meta'] is Map ? Map<String, dynamic>.from(data['meta'] as Map) : null;
      final items = (data['data'] as List)
          .map((e) => StudentModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      return {
        'students': items,
        'total': _asInt(data['total'] ?? meta?['total']),
        'last_page': _asInt(data['last_page'] ?? meta?['last_page']),
      };
    } on DioException catch (e) {
      throw _unwrap(e);
    }
  }

  Future<StudentModel> getStudent(int id) async {
    try {
      final response = await _dio.get(ApiConstants.student(id));
      return StudentModel.fromJson(_studentMap(response.data));
    } on DioException catch (e) {
      throw _unwrap(e);
    }
  }

  Future<StudentModel> createStudent(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post(ApiConstants.students, data: data);
      return StudentModel.fromJson(_studentMap(response.data));
    } on DioException catch (e) {
      throw _unwrap(e);
    }
  }

  Future<StudentModel> updateStudent(int id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.put(ApiConstants.student(id), data: data);
      return StudentModel.fromJson(_studentMap(response.data));
    } on DioException catch (e) {
      throw _unwrap(e);
    }
  }

  Future<void> deleteStudent(int id) async {
    try {
      await _dio.delete(ApiConstants.student(id));
    } on DioException catch (e) {
      throw _unwrap(e);
    }
  }

  Map<String, dynamic> _studentMap(dynamic body) {
    final map = Map<String, dynamic>.from(body as Map);
    if (map['id'] == null && map['data'] is Map) {
      return Map<String, dynamic>.from(map['data'] as Map);
    }
    return map;
  }

  int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.parse(value.toString());
  }

  AppException _unwrap(DioException e) {
    final error = e.error;
    if (error is AppException) return error;
    return DioClient.mapError(e);
  }
}
