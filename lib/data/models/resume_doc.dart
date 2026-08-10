import 'package:uuid/uuid.dart';

class ResumeDoc {
  String id;
  String title;
  String format; // Reverse-Chronological | Functional | Combination | Targeted
  String template; // ATS-Friendly | Modern | Professional | Creative | Executive
  String accentColorHex;
  String createdAt;
  Map<String, dynamic> snapshot;

  ResumeDoc({
    String? id,
    required this.title,
    required this.format,
    required this.template,
    this.accentColorHex = '#0F2A43',
    String? createdAt,
    required this.snapshot,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now().toIso8601String();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'format': format,
      'template': template,
      'accent_color': accentColorHex,
      'created_at': createdAt,
      'snapshot': snapshot,
    };
  }

  factory ResumeDoc.fromJson(Map<String, dynamic> json) {
    return ResumeDoc(
      id: json['id'] as String?,
      title: json['title'] as String? ?? 'Untitled Resume',
      format: json['format'] as String? ?? 'Reverse-Chronological',
      template: json['template'] as String? ?? 'ATS-Friendly',
      accentColorHex: json['accent_color'] as String? ?? json['accentColorHex'] as String? ?? '#0F2A43',
      createdAt: json['created_at'] as String? ?? json['createdAt'] as String? ?? DateTime.now().toIso8601String(),
      snapshot: Map<String, dynamic>.from(json['snapshot'] as Map? ?? {}),
    );
  }
}
