import 'package:uuid/uuid.dart';

enum SkillLevel { beginner, intermediate, expert }

class Skill {
  String id;
  String name;
  SkillLevel level;

  Skill({
    String? id,
    required this.name,
    this.level = SkillLevel.intermediate,
  }) : id = id ?? const Uuid().v4();

  String get levelName {
    switch (level) {
      case SkillLevel.beginner:
        return 'Beginner';
      case SkillLevel.intermediate:
        return 'Intermediate';
      case SkillLevel.expert:
        return 'Expert';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'level': level.index,
    };
  }

  factory Skill.fromJson(Map<String, dynamic> json) {
    int lvlIdx = json['level'] as int? ?? 1;
    if (lvlIdx < 0 || lvlIdx > 2) lvlIdx = 1;
    return Skill(
      id: json['id'] as String?,
      name: json['name'] as String? ?? '',
      level: SkillLevel.values[lvlIdx],
    );
  }
}
