import 'package:uuid/uuid.dart';

class Achievement {
  String id;
  String title;
  String date; // ISO yyyy-MM
  String description;

  Achievement({
    String? id,
    this.title = '',
    this.date = '',
    this.description = '',
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'date': date,
      'description': description,
    };
  }

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id'] as String?,
      title: json['title'] as String? ?? '',
      date: json['date'] as String? ?? '',
      description: json['description'] as String? ?? '',
    );
  }
}
