import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../data/models/extra_item.dart';
import '../../../data/repositories/profile_repository.dart';

class Step4Projects extends StatefulWidget {
  const Step4Projects({super.key});

  @override
  State<Step4Projects> createState() => _Step4ProjectsState();
}

class _Step4ProjectsState extends State<Step4Projects> {
  void _openEditDialog([ProjectItem? existing]) {
    final isEditing = existing != null;
    final item = existing ?? ProjectItem();

    final nameCtrl = TextEditingController(text: item.name);
    final datesCtrl = TextEditingController(text: item.dates);
    final linkCtrl = TextEditingController(text: item.link);
    final descCtrl = TextEditingController(text: item.description);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final isDark = Theme.of(context).brightness == Brightness.dark;

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(isEditing ? 'Edit Project 🚀' : 'Add Project 🚀', style: AppTypography.titleLarge(isDark: isDark)),
                    const SizedBox(height: 12),
                    AppTextField(label: 'Project Name / Title *', hint: 'e.g. NutriLens - AI Diet Tracker', controller: nameCtrl),
                    const SizedBox(height: 12),
                    AppTextField(label: 'Dates / Duration', hint: 'e.g. Jan 2024 – Mar 2024', controller: datesCtrl),
                    const SizedBox(height: 12),
                    AppTextField(label: 'Project Link / URL', hint: 'e.g. https://github.com/username/project', controller: linkCtrl),
                    const SizedBox(height: 12),
                    AppTextField(label: 'Description & Key Highlights', hint: 'Describe tech stack, features delivered, outcomes...', controller: descCtrl, maxLines: 3),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.secondaryGold,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          if (nameCtrl.text.trim().isEmpty) return;
                          item.name = nameCtrl.text.trim();
                          item.dates = datesCtrl.text.trim();
                          item.link = linkCtrl.text.trim();
                          item.description = descCtrl.text.trim();

                          final repo = context.read<ProfileRepository>();
                          final list = List<ProjectItem>.from(repo.projects);
                          if (isEditing) {
                            final idx = list.indexWhere((p) => p.id == item.id);
                            if (idx >= 0) list[idx] = item;
                          } else {
                            list.add(item);
                          }
                          repo.saveProjects(list);
                          Navigator.pop(context);
                        },
                        child: Text('Save Project', style: AppTypography.buttonText(color: AppColors.primary)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final projects = context.watch<ProfileRepository>().projects;

    return Column(
      children: [
        if (projects.isEmpty) ...[
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Text(
              'No projects added yet. (Optional - tap below to showcase your portfolio or projects)',
              style: AppTypography.bodyMedium(isDark: isDark),
              textAlign: TextAlign.center,
            ),
          ),
        ] else ...[
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: projects.length,
            itemBuilder: (context, index) {
              final item = projects[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                child: SectionCard(
                  onTap: () => _openEditDialog(item),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.name, style: AppTypography.titleMedium(isDark: isDark)),
                            if (item.dates.isNotEmpty)
                              Text(item.dates, style: AppTypography.caption(isDark: isDark).copyWith(color: AppColors.secondaryGold)),
                            if (item.description.isNotEmpty)
                              Text(item.description, style: AppTypography.bodyMedium(isDark: isDark).copyWith(fontSize: 13), maxLines: 2, overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                        onPressed: () async {
                          final confirm = await ConfirmDialog.show(context, title: 'Delete Project', message: 'Delete ${item.name}?');
                          if (confirm == true && mounted) {
                            final list = List<ProjectItem>.from(projects)..removeWhere((p) => p.id == item.id);
                            context.read<ProfileRepository>().saveProjects(list);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _openEditDialog(),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, 50),
            side: const BorderSide(color: AppColors.secondaryGold, width: 1.5),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          icon: const Icon(Icons.add, color: AppColors.secondaryGold),
          label: Text('＋ Add Project', style: AppTypography.buttonText(color: AppColors.secondaryGold)),
        ),
      ],
    );
  }
}
