import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/splash_screen.dart';
import '../../features/auth/onboarding_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/signup_screen.dart';
import '../../features/auth/forgot_password_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/profile/my_info_screen.dart';
import '../../features/profile/wizard_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/resume/format_picker_screen.dart';
import '../../features/resume/template_picker_screen.dart';
import '../../features/resume/preview_edit_screen.dart';
import '../../features/resume/pdf_export_screen.dart';
import '../theme/colors.dart';

class MainShellScreen extends StatefulWidget {
  final Widget child;
  final Function(ThemeMode) onThemeModeChanged;
  final ThemeMode currentThemeMode;

  const MainShellScreen({
    super.key,
    required this.child,
    required this.onThemeModeChanged,
    required this.currentThemeMode,
  });

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;

  void _onTap(int index) {
    setState(() => _currentIndex = index);
    switch (index) {
      case 0:
        context.go('/home');
        break;
      case 1:
        context.go('/my-info');
        break;
      case 2:
        context.go('/settings');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTap,
        selectedItemColor: AppColors.secondaryGold,
        unselectedItemColor: AppColors.textSecondaryLight,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.badge_outlined), activeIcon: Icon(Icons.badge), label: 'My Info'),
          BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), activeIcon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}

GoRouter createRouter({
  required Function(ThemeMode) onThemeModeChanged,
  required ThemeMode currentThemeMode,
}) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
      GoRoute(path: '/onboarding', builder: (context, state) => const OnboardingScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/signup', builder: (context, state) => const SignUpScreen()),
      GoRoute(path: '/forgot-password', builder: (context, state) => const ForgotPasswordScreen()),

      ShellRoute(
        builder: (context, state, child) => MainShellScreen(
          onThemeModeChanged: onThemeModeChanged,
          currentThemeMode: currentThemeMode,
          child: child,
        ),
        routes: [
          GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
          GoRoute(path: '/my-info', builder: (context, state) => const MyInfoScreen()),
          GoRoute(
            path: '/settings',
            builder: (context, state) => SettingsScreen(
              onThemeModeChanged: onThemeModeChanged,
              currentThemeMode: currentThemeMode,
            ),
          ),
        ],
      ),

      GoRoute(
        path: '/wizard',
        builder: (context, state) {
          final stepStr = state.uri.queryParameters['step'];
          final step = stepStr != null ? int.tryParse(stepStr) ?? 1 : 1;
          return WizardScreen(initialStep: step);
        },
      ),

      GoRoute(path: '/create-resume', builder: (context, state) => const FormatPickerScreen()),

      GoRoute(
        path: '/select-template',
        builder: (context, state) {
          final format = state.uri.queryParameters['format'] ?? 'Reverse-Chronological';
          return TemplatePickerScreen(format: format);
        },
      ),

      GoRoute(
        path: '/preview-edit',
        builder: (context, state) {
          final format = state.uri.queryParameters['format'] ?? 'Reverse-Chronological';
          final template = state.uri.queryParameters['template'] ?? 'ATS-Friendly';
          final color = state.uri.queryParameters['color'] ?? '#0F2A43';
          return PreviewEditScreen(format: format, template: template, accentColorHex: color);
        },
      ),

      GoRoute(
        path: '/export-pdf',
        builder: (context, state) {
          final format = state.uri.queryParameters['format'] ?? 'Reverse-Chronological';
          final template = state.uri.queryParameters['template'] ?? 'ATS-Friendly';
          final color = state.uri.queryParameters['color'] ?? '#0F2A43';
          final snapshot = state.extra as Map<String, dynamic>?;
          return PdfExportScreen(format: format, template: template, accentColorHex: color, snapshot: snapshot);
        },
      ),
    ],
  );
}
