import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../data/models/skill.dart';
import '../../../data/repositories/profile_repository.dart';

class Step5Skills extends StatefulWidget {
  const Step5Skills({super.key});

  @override
  State<Step5Skills> createState() => _Step5SkillsState();
}

class _Step5SkillsState extends State<Step5Skills> {
  final TextEditingController _skillInputController = TextEditingController();

  static const List<String> commonSkillSuggestions = [
    'Flutter', 'Dart', 'Python', 'React', 'JavaScript', 'TypeScript', 'Node.js',
    'SQL', 'Git', 'REST APIs', 'Firebase', 'Supabase', 'Agile', 'Docker', 'AWS',
    'UI/UX Design', 'Project Management', 'Problem Solving', 'Leadership'
  ];

  void _addSkill(String name, [SkillLevel level = SkillLevel.intermediate]) {
    final clean = name.trim();
    if (clean.isEmpty) return;
    final repo = context.read<ProfileRepository>();
    final list = List<Skill>.from(repo.skills);
    if (!list.any((s) => s.name.toLowerCase() == clean.toLowerCase())) {
      list.add(Skill(name: clean, level: level));
      repo.saveSkills(list);
    }
    _skillInputController.clear();
  }

  void _removeSkill(String id) {
    final repo = context.read<ProfileRepository>();
    final list = List<Skill>.from(repo.skills)..removeWhere((s) => s.id == id);
    repo.saveSkills(list);
  }

  void _updateSkillLevel(Skill skill, SkillLevel newLevel) {
    final repo = context.read<ProfileRepository>();
    final list = List<Skill>.from(repo.skills);
    final idx = list.indexWhere((s) => s.id == skill.id);
    if (idx >= 0) {
      list[idx].level = newLevel;
      repo.saveSkills(list);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final skills = context.watch<ProfileRepository>().skills;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Input Box
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _skillInputController,
                style: AppTypography.bodyLarge(isDark: isDark),
                decoration: InputDecoration(
                  hintText: 'Type a skill (e.g. Flutter)...',
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.add_circle, color: AppColors.secondaryGold, size: 24),
                    onPressed: () => _addSkill(_skillInputController.text),
                  ),
                ),
                onSubmitted: (val) => _addSkill(val),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Added Skills List with 3-segment level selector
        if (skills.isNotEmpty) ...[
          Text('Your Skills', style: AppTypography.titleMedium(isDark: isDark)),
          const SizedBox(height: 8),
          ...skills.map((s) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(s.name, style: AppTypography.titleMedium(isDark: isDark).copyWith(fontSize: 14)),
                  ),
                  // 3-segment level selector
                  SegmentedButton<SkillLevel>(
                    segments: const [
                      ButtonSegment(value: SkillLevel.beginner, label: Text('Beg', style: TextStyle(fontSize: 10))),
                      ButtonSegment(value: SkillLevel.intermediate, label: Text('Mid', style: TextStyle(fontSize: 10))),
                      ButtonSegment(value: SkillLevel.expert, label: Text('Exp', style: TextStyle(fontSize: 10))),
                    ],
                    selected: {s.level},
                    onSelectionChanged: (set) {
                      if (set.isNotEmpty) _updateSkillLevel(s, set.first);
                    },
                    style: ButtonStyle(
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 18, color: AppColors.error),
                    onPressed: () => _removeSkill(s.id),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 16),
        ],

        // Suggestions Chips
        Text('Quick Suggestions', style: AppTypography.caption(isDark: isDark)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: commonSkillSuggestions.map((sug) {
            final isAdded = skills.any((s) => s.name.toLowerCase() == sug.toLowerCase());
            return ActionChip(
              label: Text(sug, style: TextStyle(color: isAdded ? AppColors.primary : (isDark ? Colors.white : AppColors.primary))),
              backgroundColor: isAdded ? AppColors.secondaryGold : (isDark ? AppColors.surfaceDark : AppColors.backgroundLight),
              onPressed: () {
                if (isAdded) {
                  final item = skills.firstWhere((s) => s.name.toLowerCase() == sug.toLowerCase());
                  _removeSkill(item.id);
                } else {
                  _addSkill(sug);
                }
              },
            );
          }).toList(),
        ),
      ],
    );
  }
}
