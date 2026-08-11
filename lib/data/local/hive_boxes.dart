import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/user_profile.dart';
import '../models/experience.dart';
import '../models/education.dart';
import '../models/skill.dart';
import '../models/certification.dart';
import '../models/achievement.dart';
import '../models/extra_item.dart';
import '../models/resume_doc.dart';

class HiveBoxes {
  static const String profileBoxName = 'user_profile_box';
  static const String sectionsBoxName = 'user_sections_box';
  static const String resumesBoxName = 'saved_resumes_box';
  static const String settingsBoxName = 'app_settings_box';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(profileBoxName);
    await Hive.openBox(sectionsBoxName);
    await Hive.openBox(resumesBoxName);
    await Hive.openBox(settingsBoxName);
  }

  // Profile operations
  static Box get profileBox => Hive.box(profileBoxName);
  static Box get sectionsBox => Hive.box(sectionsBoxName);
  static Box get resumesBox => Hive.box(resumesBoxName);
  static Box get settingsBox => Hive.box(settingsBoxName);

  static Future<void> saveProfile(UserProfile profile) async {
    await profileBox.put('profile', jsonEncode(profile.toJson()));
  }

  static UserProfile getProfile() {
    final raw = profileBox.get('profile');
    if (raw == null) return UserProfile();
    try {
      return UserProfile.fromJson(jsonDecode(raw as String));
    } catch (_) {
      return UserProfile();
    }
  }

  // Section list helpers
  static Future<void> saveExperiences(List<WorkExperience> list) async {
    final jsonList = list.map((e) => e.toJson()).toList();
    await sectionsBox.put('experience', jsonEncode(jsonList));
  }

  static List<WorkExperience> getExperiences() {
    final raw = sectionsBox.get('experience');
    if (raw == null) return [];
    try {
      final List decoded = jsonDecode(raw as String);
      return decoded.map((e) => WorkExperience.fromJson(Map<String, dynamic>.from(e))).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveEducation(List<Education> list) async {
    final jsonList = list.map((e) => e.toJson()).toList();
    await sectionsBox.put('education', jsonEncode(jsonList));
  }

  static List<Education> getEducation() {
    final raw = sectionsBox.get('education');
    if (raw == null) return [];
    try {
      final List decoded = jsonDecode(raw as String);
      return decoded.map((e) => Education.fromJson(Map<String, dynamic>.from(e))).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveSkills(List<Skill> list) async {
    final jsonList = list.map((e) => e.toJson()).toList();
    await sectionsBox.put('skills', jsonEncode(jsonList));
  }

  static List<Skill> getSkills() {
    final raw = sectionsBox.get('skills');
    if (raw == null) return [];
    try {
      final List decoded = jsonDecode(raw as String);
      return decoded.map((e) => Skill.fromJson(Map<String, dynamic>.from(e))).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveCertifications(List<Certification> list) async {
    final jsonList = list.map((e) => e.toJson()).toList();
    await sectionsBox.put('certifications', jsonEncode(jsonList));
  }

  static List<Certification> getCertifications() {
    final raw = sectionsBox.get('certifications');
    if (raw == null) return [];
    try {
      final List decoded = jsonDecode(raw as String);
      return decoded.map((e) => Certification.fromJson(Map<String, dynamic>.from(e))).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveAchievements(List<Achievement> list) async {
    final jsonList = list.map((e) => e.toJson()).toList();
    await sectionsBox.put('achievements', jsonEncode(jsonList));
  }

  static List<Achievement> getAchievements() {
    final raw = sectionsBox.get('achievements');
    if (raw == null) return [];
    try {
      final List decoded = jsonDecode(raw as String);
      return decoded.map((e) => Achievement.fromJson(Map<String, dynamic>.from(e))).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveProjects(List<ProjectItem> list) async {
    final jsonList = list.map((e) => e.toJson()).toList();
    await sectionsBox.put('projects', jsonEncode(jsonList));
  }

  static List<ProjectItem> getProjects() {
    final raw = sectionsBox.get('projects');
    if (raw == null) return [];
    try {
      final List decoded = jsonDecode(raw as String);
      return decoded.map((e) => ProjectItem.fromJson(Map<String, dynamic>.from(e))).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveLanguages(List<LanguageItem> list) async {
    final jsonList = list.map((e) => e.toJson()).toList();
    await sectionsBox.put('languages', jsonEncode(jsonList));
  }

  static List<LanguageItem> getLanguages() {
    final raw = sectionsBox.get('languages');
    if (raw == null) return [];
    try {
      final List decoded = jsonDecode(raw as String);
      return decoded.map((e) => LanguageItem.fromJson(Map<String, dynamic>.from(e))).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveHobbies(List<String> hobbies) async {
    await sectionsBox.put('hobbies', jsonEncode(hobbies));
  }

  static List<String> getHobbies() {
    final raw = sectionsBox.get('hobbies');
    if (raw == null) return [];
    try {
      final List decoded = jsonDecode(raw as String);
      return decoded.map((e) => e.toString()).toList();
    } catch (_) {
      return [];
    }
  }

  // Resumes operations
  static Future<void> saveResumes(List<ResumeDoc> list) async {
    final jsonList = list.map((e) => e.toJson()).toList();
    await resumesBox.put('resumes', jsonEncode(jsonList));
  }

  static List<ResumeDoc> getResumes() {
    final raw = resumesBox.get('resumes');
    if (raw == null) return [];
    try {
      final List decoded = jsonDecode(raw as String);
      return decoded.map((e) => ResumeDoc.fromJson(Map<String, dynamic>.from(e))).toList();
    } catch (_) {
      return [];
    }
  }

  static ThemeMode getThemeMode() {
    final modeStr = settingsBox.get('theme_mode', defaultValue: 'system') as String;
    switch (modeStr) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  static Future<void> saveThemeMode(ThemeMode mode) async {
    String modeStr = 'system';
    if (mode == ThemeMode.light) modeStr = 'light';
    if (mode == ThemeMode.dark) modeStr = 'dark';
    await settingsBox.put('theme_mode', modeStr);
  }

  static Future<void> clearAll() async {
    await profileBox.clear();
    await sectionsBox.clear();
    await resumesBox.clear();
  }
}
