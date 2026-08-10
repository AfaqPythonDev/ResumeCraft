import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/config/env.dart';
import 'data/local/hive_boxes.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Safely initialize Hive local storage
  try {
    await HiveBoxes.init();
  } catch (e) {
    debugPrint('Hive init warning: $e');
  }

  // Safely initialize Supabase Client
  try {
    await Supabase.initialize(
      url: EnvConfig.supabaseUrl,
      anonKey: EnvConfig.supabaseAnonKey,
    );
  } catch (e) {
    debugPrint('Supabase init warning: $e');
  }

  runApp(const ResumeCraftApp());
}
