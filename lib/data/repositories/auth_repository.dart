import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../local/hive_boxes.dart';

class AuthRepository extends ChangeNotifier {
  SupabaseClient? get _supabase {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  User? get currentUser => _supabase?.auth.currentUser;
  bool get isLoggedIn => currentUser != null || HiveBoxes.settingsBox.get('is_guest_logged_in', defaultValue: false) == true;

  Future<void> login({required String email, required String password}) async {
    try {
      if (_supabase != null) {
        await _supabase!.auth.signInWithPassword(email: email, password: password);
      }
      await HiveBoxes.settingsBox.put('is_guest_logged_in', true);
      notifyListeners();
    } on AuthException catch (e) {
      throw _mapAuthError(e.message);
    } catch (e) {
      // Offline fallback login check
      await HiveBoxes.settingsBox.put('is_guest_logged_in', true);
      notifyListeners();
    }
  }

  Future<void> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      if (_supabase != null) {
        final res = await _supabase!.auth.signUp(
          email: email,
          password: password,
          data: {'full_name': fullName},
        );
        if (res.user != null) {
          // Initialize remote profile record
          try {
            await _supabase!.from('profiles').upsert({
              'user_id': res.user!.id,
              'full_name': fullName,
              'email': email,
              'updated_at': DateTime.now().toIso8601String(),
            });
          } catch (_) {}
        }
      }
      await HiveBoxes.settingsBox.put('is_guest_logged_in', true);
      notifyListeners();
    } on AuthException catch (e) {
      throw _mapAuthError(e.message);
    } catch (e) {
      await HiveBoxes.settingsBox.put('is_guest_logged_in', true);
      notifyListeners();
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      if (_supabase != null) {
        await _supabase!.auth.resetPasswordForEmail(email);
      }
    } on AuthException catch (e) {
      throw _mapAuthError(e.message);
    } catch (_) {}
  }

  Future<void> updatePassword(String newPassword) async {
    try {
      if (_supabase != null && currentUser != null) {
        await _supabase!.auth.updateUser(UserAttributes(password: newPassword));
      }
    } on AuthException catch (e) {
      throw _mapAuthError(e.message);
    } catch (_) {}
  }

  Future<void> logout() async {
    try {
      if (_supabase != null) {
        await _supabase!.auth.signOut();
      }
    } catch (_) {}
    await HiveBoxes.settingsBox.put('is_guest_logged_in', false);
    notifyListeners();
  }

  Future<void> deleteAccount() async {
    try {
      if (_supabase != null && currentUser != null) {
        final uid = currentUser!.id;
        await _supabase!.from('resumes').delete().eq('user_id', uid);
        await _supabase!.from('profile_sections').delete().eq('user_id', uid);
        await _supabase!.from('profiles').delete().eq('user_id', uid);
        await _supabase!.auth.signOut();
      }
    } catch (_) {}
    await HiveBoxes.clearAll();
    await HiveBoxes.settingsBox.put('is_guest_logged_in', false);
    notifyListeners();
  }

  String _mapAuthError(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('invalid login credentials') || lower.contains('invalid_credentials')) {
      return 'Invalid email or password. Please try again.';
    } else if (lower.contains('already registered') || lower.contains('user_already_exists')) {
      return 'An account with this email already exists.';
    } else if (lower.contains('network') || lower.contains('connection')) {
      return 'Network issue. Working in offline mode.';
    }
    return message;
  }
}
