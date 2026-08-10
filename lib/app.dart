import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/profile_repository.dart';
import 'data/repositories/resume_repository.dart';

class ResumeCraftApp extends StatefulWidget {
  const ResumeCraftApp({super.key});

  @override
  State<ResumeCraftApp> createState() => _ResumeCraftAppState();
}

class _ResumeCraftAppState extends State<ResumeCraftApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _updateThemeMode(ThemeMode mode) {
    setState(() => _themeMode = mode);
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthRepository()),
        ChangeNotifierProvider(create: (_) => ProfileRepository()),
        ChangeNotifierProvider(create: (_) => ResumeRepository()),
      ],
      child: MaterialApp.router(
        title: 'ResumeCraft',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: _themeMode,
        routerConfig: createRouter(
          onThemeModeChanged: _updateThemeMode,
          currentThemeMode: _themeMode,
        ),
      ),
    );
  }
}
