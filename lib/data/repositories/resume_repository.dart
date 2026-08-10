import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/resume_doc.dart';
import '../local/hive_boxes.dart';

class ResumeRepository extends ChangeNotifier {
  List<ResumeDoc> _resumes = [];

  List<ResumeDoc> get resumes => List.unmodifiable(_resumes);

  SupabaseClient? get _supabase {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  ResumeRepository() {
    loadLocalResumes();
  }

  void loadLocalResumes() {
    _resumes = HiveBoxes.getResumes();
    notifyListeners();
  }

  Future<void> saveResume(ResumeDoc doc) async {
    final idx = _resumes.indexWhere((r) => r.id == doc.id);
    if (idx >= 0) {
      _resumes[idx] = doc;
    } else {
      _resumes.insert(0, doc);
    }
    await HiveBoxes.saveResumes(_resumes);
    notifyListeners();
    _syncResumeCloud(doc);
  }

  Future<void> duplicateResume(ResumeDoc doc) async {
    final copy = ResumeDoc(
      title: '${doc.title} (Copy)',
      format: doc.format,
      template: doc.template,
      accentColorHex: doc.accentColorHex,
      snapshot: Map<String, dynamic>.from(doc.snapshot),
    );
    await saveResume(copy);
  }

  Future<void> renameResume(String id, String newTitle) async {
    final idx = _resumes.indexWhere((r) => r.id == id);
    if (idx >= 0) {
      _resumes[idx].title = newTitle;
      await HiveBoxes.saveResumes(_resumes);
      notifyListeners();
      _syncResumeCloud(_resumes[idx]);
    }
  }

  Future<void> deleteResume(String id) async {
    _resumes.removeWhere((r) => r.id == id);
    await HiveBoxes.saveResumes(_resumes);
    notifyListeners();
    _deleteResumeCloud(id);
  }

  Future<void> _syncResumeCloud(ResumeDoc doc) async {
    try {
      final user = _supabase?.auth.currentUser;
      if (user != null) {
        await _supabase!.from('resumes').upsert({
          'id': doc.id,
          'user_id': user.id,
          'title': doc.title,
          'format': doc.format,
          'template': doc.template,
          'snapshot': doc.snapshot,
          'created_at': doc.createdAt,
        });
      }
    } catch (_) {}
  }

  Future<void> _deleteResumeCloud(String id) async {
    try {
      final user = _supabase?.auth.currentUser;
      if (user != null) {
        await _supabase!.from('resumes').delete().eq('id', id);
      }
    } catch (_) {}
  }
}
