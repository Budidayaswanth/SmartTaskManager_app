import 'package:go_router/go_router.dart';
import 'package:smarttask_app/features/auth/login_page.dart';
import 'package:smarttask_app/features/auth/register_page.dart';
import 'package:smarttask_app/features/home/home_page.dart';
import 'package:smarttask_app/features/splash/splash_page.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (_, __) => const SplashPage()),
    GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
    GoRoute(path: '/register', builder: (_, __) => const RegisterPage()),
    GoRoute(path: '/home', builder: (_, __) => const HomePage()),
  ],
);
