import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../data/models/extra_item.dart';
import '../../../data/repositories/profile_repository.dart';

class Step8Extras extends StatefulWidget {
  const Step8Extras({super.key});

  @override
  State<Step8Extras> createState() => _Step8ExtrasState();
}

class _Step8ExtrasState extends State<Step8Extras> {
  final TextEditingController _hobbyInputController = TextEditingController();

  void _addHobby(String val) {
    final clean = val.trim();
    if (clean.isEmpty) return;
    final repo = context.read<ProfileRepository>();
    final list = List<String>.from(repo.hobbies);
    if (!list.contains(clean)) {
      list.add(clean);
      repo.saveHobbies(list);
    }
    _hobbyInputController.clear();
  }

  void _removeHobby(String item) {
    final repo = context.read<ProfileRepository>();
    final list = List<String>.from(repo.hobbies)..remove(item);
    repo.saveHobbies(list);
  }

  void _addLanguage(String name, String proficiency) {
    if (name.trim().isEmpty) return;
    final repo = context.read<ProfileRepository>();
    final list = List<LanguageItem>.from(repo.languages);
    list.add(LanguageItem(name: name.trim(), proficiency: proficiency));
    repo.saveLanguages(list);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hobbies = context.watch<ProfileRepository>().hobbies;
    final languages = context.watch<ProfileRepository>().languages;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Languages Section
        Text('Languages 🌐', style: AppTypography.titleMedium(isDark: isDark)),
        const SizedBox(height: 8),
        if (languages.isNotEmpty) ...[
          Wrap(
            spacing: 8,
            children: languages.map((lang) {
              return Chip(
                label: Text('${lang.name} (${lang.proficiency})'),
                onDeleted: () {
                  final repo = context.read<ProfileRepository>();
                  final list = List<LanguageItem>.from(repo.languages)..removeWhere((l) => l.id == lang.id);
                  repo.saveLanguages(list);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
        ],
        ElevatedButton.icon(
          onPressed: () {
            final nameCtrl = TextEditingController();
            String prof = 'Fluent';
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: Text('Add Language', style: AppTypography.titleLarge(isDark: isDark)),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppTextField(label: 'Language Name', hint: 'e.g. Spanish', controller: nameCtrl),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: prof,
                      items: ['Native', 'Fluent', 'Intermediate', 'Basic']
                          .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                          .toList(),
                      onChanged: (val) => prof = val ?? 'Fluent',
                      decoration: const InputDecoration(labelText: 'Proficiency'),
                    ),
                  ],
                ),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                  ElevatedButton(
                    onPressed: () {
                      _addLanguage(nameCtrl.text, prof);
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.secondaryGold),
                    child: Text('Add', style: AppTypography.buttonText(color: AppColors.primary)),
                  ),
                ],
              ),
            );
          },
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
          icon: const Icon(Icons.add, size: 18, color: Colors.white),
          label: Text('Add Language', style: AppTypography.buttonText(color: Colors.white).copyWith(fontSize: 13)),
        ),
        const SizedBox(height: 24),

        // Hobbies Section
        Text('Hobbies & Interests 🎯', style: AppTypography.titleMedium(isDark: isDark)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _hobbyInputController,
                style: AppTypography.bodyMedium(isDark: isDark),
                decoration: const InputDecoration(
                  hintText: 'e.g. Photography, Chess, Marathon Running',
                  contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
                onSubmitted: _addHobby,
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () => _addHobby(_hobbyInputController.text),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.secondaryGold, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14)),
              child: Text('Add', style: AppTypography.buttonText(color: AppColors.primary).copyWith(fontSize: 13)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (hobbies.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: hobbies.map((h) {
              return Chip(
                label: Text(h),
                onDeleted: () => _removeHobby(h),
              );
            }).toList(),
          ),
      ],
    );
  }
}
