import 'package:uuid/uuid.dart';

class ProjectItem {
  String id;
  String name;
  String dates;
  String description;
  String link;

  ProjectItem({
    String? id,
    this.name = '',
    this.dates = '',
    this.description = '',
    this.link = '',
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'dates': dates,
        'description': description,
        'link': link,
      };

  factory ProjectItem.fromJson(Map<String, dynamic> json) => ProjectItem(
        id: json['id'] as String?,
        name: json['name'] as String? ?? '',
        dates: json['dates'] as String? ?? '',
        description: json['description'] as String? ?? '',
        link: json['link'] as String? ?? '',
      );
}

class LanguageItem {
  String id;
  String name;
  String proficiency; // Native, Fluent, Intermediate, Basic

  LanguageItem({
    String? id,
    this.name = '',
    this.proficiency = 'Fluent',
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'proficiency': proficiency,
      };

  factory LanguageItem.fromJson(Map<String, dynamic> json) => LanguageItem(
        id: json['id'] as String?,
        name: json['name'] as String? ?? '',
        proficiency: json['proficiency'] as String? ?? 'Fluent',
      );
}
