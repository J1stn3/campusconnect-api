import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../app_navigator.dart';
import '../features/students/domain/entities/student.dart';
import '../features/students/presentation/providers/student_provider.dart';
import '../features/students/presentation/screens/student_detail_screen.dart';
import '../features/students/presentation/screens/student_form_screen.dart';
import '../features/students/presentation/screens/student_list_screen.dart';
import '../screens/home_screen.dart';
import '../screens/login_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/register_screen.dart';
import '../screens/splash_screen.dart';

final appRouter = GoRouter(
  navigatorKey: navigatorKey,
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
    GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
    GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
    GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
    GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
    GoRoute(path: '/students', builder: (_, _) => const StudentListScreen()),
    GoRoute(path: '/students/create', builder: (_, _) => const StudentFormScreen()),
    GoRoute(
      path: '/students/:id',
      builder: (_, state) {
        final id = int.parse(state.pathParameters['id']!);
        return StudentDetailScreen(studentId: id);
      },
    ),
    GoRoute(
      path: '/students/:id/edit',
      builder: (context, state) {
        final extra = state.extra;
        if (extra is Student) return StudentFormScreen(student: extra);
        final id = int.parse(state.pathParameters['id']!);
        final students = ProviderScope.containerOf(context).read(studentListProvider).students;
        for (final item in students) {
          if (item.id == id) return StudentFormScreen(student: item);
        }
        return StudentFormScreen(studentId: id);
      },
    ),
  ],
);

final routerProvider = Provider<GoRouter>((ref) => appRouter);
