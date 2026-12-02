import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'app/app.dart';
import 'features/students/data/models/student_model.dart';

export 'app/app.dart';
export 'app_navigator.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _openStudentCache();
  runApp(const ProviderScope(child: CampusConnectApp()));
}

Future<void> _openStudentCache() async {
  try {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(StudentModelAdapter());
    }
    await Hive.openBox<StudentModel>('students_cache');
  } catch (error) {
    debugPrint('Offline student cache is unavailable: $error');
  }
}
