import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_profile.dart';
import '../models/experience.dart';
import '../models/education.dart';
import '../models/skill.dart';
import '../models/certification.dart';
import '../models/achievement.dart';
import '../models/extra_item.dart';
import '../local/hive_boxes.dart';

class ProfileRepository extends ChangeNotifier {
  UserProfile _userProfile = UserProfile();
  List<WorkExperience> _experiences = [];
  List<Education> _education = [];
  List<Skill> _skills = [];
  List<Certification> _certifications = [];
  List<Achievement> _achievements = [];
  List<ProjectItem> _projects = [];
  List<LanguageItem> _languages = [];
  List<String> _hobbies = [];

  UserProfile get userProfile => _userProfile;
  List<WorkExperience> get experiences => _experiences;
  List<Education> get education => _education;
  List<Skill> get skills => _skills;
  List<Certification> get certifications => _certifications;
  List<Achievement> get achievements => _achievements;
  List<ProjectItem> get projects => _projects;
  List<LanguageItem> get languages => _languages;
  List<String> get hobbies => _hobbies;

  SupabaseClient? get _supabase {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  ProfileRepository() {
    loadLocalData();
  }

  void loadLocalData() {
    _userProfile = HiveBoxes.getProfile();
    _experiences = HiveBoxes.getExperiences();
    _education = HiveBoxes.getEducation();
    _skills = HiveBoxes.getSkills();
    _certifications = HiveBoxes.getCertifications();
    _achievements = HiveBoxes.getAchievements();
    _projects = HiveBoxes.getProjects();
    _languages = HiveBoxes.getLanguages();
    _hobbies = HiveBoxes.getHobbies();
    notifyListeners();
  }

  /// Computes profile completeness score (0 to 100%)
  int get completenessPercentage {
    int score = 0;
    if (_userProfile.fullName.isNotEmpty && _userProfile.email.isNotEmpty) score += 20;
    if (_userProfile.summary.isNotEmpty) score += 15;
    if (_experiences.isNotEmpty) score += 25;
    if (_education.isNotEmpty) score += 20;
    if (_skills.isNotEmpty) score += 10;
    if (_certifications.isNotEmpty || _achievements.isNotEmpty || _projects.isNotEmpty) score += 10;
    return score.clamp(0, 100);
  }

  int get firstIncompleteStep {
    if (_userProfile.fullName.isEmpty || _userProfile.email.isEmpty) return 1;
    if (_userProfile.summary.isEmpty) return 2;
    if (_experiences.isEmpty) return 3;
    if (_education.isEmpty) return 4;
    if (_skills.isEmpty) return 5;
    if (_certifications.isEmpty) return 6;
    if (_achievements.isEmpty) return 7;
    return 8;
  }

  Future<void> saveProfile(UserProfile profile) async {
    _userProfile = profile;
    await HiveBoxes.saveProfile(profile);
    notifyListeners();
    _syncProfileCloud();
  }

  Future<void> saveExperiences(List<WorkExperience> list) async {
    _experiences = List.from(list);
    await HiveBoxes.saveExperiences(list);
    notifyListeners();
    _syncSectionCloud('experience', list.map((e) => e.toJson()).toList());
  }

  Future<void> saveEducation(List<Education> list) async {
    _education = List.from(list);
    await HiveBoxes.saveEducation(list);
    notifyListeners();
    _syncSectionCloud('education', list.map((e) => e.toJson()).toList());
  }

  Future<void> saveSkills(List<Skill> list) async {
    _skills = List.from(list);
    await HiveBoxes.saveSkills(list);
    notifyListeners();
    _syncSectionCloud('skill', list.map((e) => e.toJson()).toList());
  }

  Future<void> saveCertifications(List<Certification> list) async {
    _certifications = List.from(list);
    await HiveBoxes.saveCertifications(list);
    notifyListeners();
    _syncSectionCloud('certification', list.map((e) => e.toJson()).toList());
  }

  Future<void> saveAchievements(List<Achievement> list) async {
    _achievements = List.from(list);
    await HiveBoxes.saveAchievements(list);
    notifyListeners();
    _syncSectionCloud('achievement', list.map((e) => e.toJson()).toList());
  }

  Future<void> saveProjects(List<ProjectItem> list) async {
    _projects = List.from(list);
    await HiveBoxes.saveProjects(list);
    notifyListeners();
    _syncSectionCloud('project', list.map((e) => e.toJson()).toList());
  }

  Future<void> saveLanguages(List<LanguageItem> list) async {
    _languages = List.from(list);
    await HiveBoxes.saveLanguages(list);
    notifyListeners();
    _syncSectionCloud('language', list.map((e) => e.toJson()).toList());
  }

  Future<void> saveHobbies(List<String> list) async {
    _hobbies = List.from(list);
    await HiveBoxes.saveHobbies(list);
    notifyListeners();
    _syncSectionCloud('hobby', list);
  }

  Map<String, dynamic> exportProfileSnapshot() {
    return {
      'profile': _userProfile.toJson(),
      'experience': _experiences.map((e) => e.toJson()).toList(),
      'education': _education.map((e) => e.toJson()).toList(),
      'skills': _skills.map((e) => e.toJson()).toList(),
      'certifications': _certifications.map((e) => e.toJson()).toList(),
      'achievements': _achievements.map((e) => e.toJson()).toList(),
      'projects': _projects.map((e) => e.toJson()).toList(),
      'languages': _languages.map((e) => e.toJson()).toList(),
      'hobbies': _hobbies,
    };
  }

  Future<void> _syncProfileCloud() async {
    try {
      final user = _supabase?.auth.currentUser;
      if (user != null) {
        await _supabase!.from('profiles').upsert({
          'user_id': user.id,
          ..._userProfile.toJson(),
          'updated_at': DateTime.now().toIso8601String(),
        });
      }
    } catch (_) {}
  }

  Future<void> _syncSectionCloud(String type, dynamic payload) async {
    try {
      final user = _supabase?.auth.currentUser;
      if (user != null) {
        await _supabase!.from('profile_sections').upsert({
          'user_id': user.id,
          'section_type': type,
          'data': payload,
          'updated_at': DateTime.now().toIso8601String(),
        });
      }
    } catch (_) {}
  }
}
