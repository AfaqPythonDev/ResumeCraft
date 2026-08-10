import 'package:uuid/uuid.dart';

class Education {
  String id;
  String degree;
  String institution;
  String location;
  String startDate; // ISO yyyy-MM
  String endDate;   // ISO yyyy-MM
  bool isCurrent;
  String gpa;
  String notes;

  Education({
    String? id,
    this.degree = '',
    this.institution = '',
    this.location = '',
    this.startDate = '',
    this.endDate = '',
    this.isCurrent = false,
    this.gpa = '',
    this.notes = '',
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'degree': degree,
      'institution': institution,
      'location': location,
      'start_date': startDate,
      'end_date': endDate,
      'is_current': isCurrent,
      'gpa': gpa,
      'notes': notes,
    };
  }

  factory Education.fromJson(Map<String, dynamic> json) {
    return Education(
      id: json['id'] as String?,
      degree: json['degree'] as String? ?? '',
      institution: json['institution'] as String? ?? '',
      location: json['location'] as String? ?? '',
      startDate: json['start_date'] as String? ?? json['startDate'] as String? ?? '',
      endDate: json['end_date'] as String? ?? json['endDate'] as String? ?? '',
      isCurrent: json['is_current'] as bool? ?? json['isCurrent'] as bool? ?? false,
      gpa: json['gpa'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
    );
  }

  Education copyWith({
    String? id,
    String? degree,
    String? institution,
    String? location,
    String? startDate,
    String? endDate,
    bool? isCurrent,
    String? gpa,
    String? notes,
  }) {
    return Education(
      id: id ?? this.id,
      degree: degree ?? this.degree,
      institution: institution ?? this.institution,
      location: location ?? this.location,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isCurrent: isCurrent ?? this.isCurrent,
      gpa: gpa ?? this.gpa,
      notes: notes ?? this.notes,
    );
  }
}
