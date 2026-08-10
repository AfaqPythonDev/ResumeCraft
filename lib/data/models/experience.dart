import 'package:uuid/uuid.dart';

class WorkExperience {
  String id;
  String jobTitle;
  String company;
  String location;
  String startDate; // ISO yyyy-MM
  String endDate;   // ISO yyyy-MM
  bool isCurrent;
  List<String> bullets;

  WorkExperience({
    String? id,
    this.jobTitle = '',
    this.company = '',
    this.location = '',
    this.startDate = '',
    this.endDate = '',
    this.isCurrent = false,
    List<String>? bullets,
  })  : id = id ?? const Uuid().v4(),
        bullets = bullets ?? [];

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'job_title': jobTitle,
      'company': company,
      'location': location,
      'start_date': startDate,
      'end_date': endDate,
      'is_current': isCurrent,
      'bullets': bullets,
    };
  }

  factory WorkExperience.fromJson(Map<String, dynamic> json) {
    return WorkExperience(
      id: json['id'] as String?,
      jobTitle: json['job_title'] as String? ?? json['jobTitle'] as String? ?? '',
      company: json['company'] as String? ?? '',
      location: json['location'] as String? ?? '',
      startDate: json['start_date'] as String? ?? json['startDate'] as String? ?? '',
      endDate: json['end_date'] as String? ?? json['endDate'] as String? ?? '',
      isCurrent: json['is_current'] as bool? ?? json['isCurrent'] as bool? ?? false,
      bullets: (json['bullets'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
    );
  }

  WorkExperience copyWith({
    String? id,
    String? jobTitle,
    String? company,
    String? location,
    String? startDate,
    String? endDate,
    bool? isCurrent,
    List<String>? bullets,
  }) {
    return WorkExperience(
      id: id ?? this.id,
      jobTitle: jobTitle ?? this.jobTitle,
      company: company ?? this.company,
      location: location ?? this.location,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isCurrent: isCurrent ?? this.isCurrent,
      bullets: bullets ?? List.from(this.bullets),
    );
  }
}
