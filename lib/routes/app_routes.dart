import 'package:flutter/material.dart';
import '../pages/login_page.dart';
import '../pages/register_page.dart';
import '../pages/home_page.dart';
import '../pages/stats_page.dart';
import '../pages/profile_page.dart';
import '../pages/editor_page.dart';
import '../pages/search_page.dart';
import '../pages/detail_page.dart';
import '../models/moment.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String stats = '/stats';
  static const String profile = '/profile';
  static const String editor = '/editor';
  static const String search = '/search';
  static const String detail = '/detail';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashPage());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginPage());
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterPage());
      case home:
        return MaterialPageRoute(builder: (_) => const HomePage());
      case stats:
        return MaterialPageRoute(builder: (_) => const StatsPage());
      case profile:
        return MaterialPageRoute(builder: (_) => const ProfilePage());
      case editor:
        final args = settings.arguments as Map<String, dynamic>?;
        final selectedDate = args?['selectedDate'] as DateTime?;
        return MaterialPageRoute(
          builder: (_) => EditorPage(selectedDate: selectedDate),
          fullscreenDialog: true,
        );
      case search:
        return MaterialPageRoute(builder: (_) => const SearchPage(), fullscreenDialog: true);
      case detail:
        final moment = settings.arguments as Moment;
        return MaterialPageRoute(builder: (_) => DetailPage(moment: moment));
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('未找到页面: ${settings.name}'),
            ),
          ),
        );
    }
  }
}

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _navigateToLogin();
  }

  Future<void> _navigateToLogin() async {
    await Future.delayed(const Duration(milliseconds: 1500));
    if (mounted) {
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E293B),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF475569), Color(0xFF1E293B)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const Icon(
                Icons.air_outlined,
                size: 36,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              '初心',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w300,
                color: Colors.white,
                letterSpacing: 4,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '记录生活 · 守护初心',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w300,
                color: Color(0xFF94A3B8),
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
