import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/month_year_picker.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/achievement.dart';
import '../../../data/repositories/profile_repository.dart';

class Step7Achievements extends StatefulWidget {
  const Step7Achievements({super.key});

  @override
  State<Step7Achievements> createState() => _Step7AchievementsState();
}

class _Step7AchievementsState extends State<Step7Achievements> {
  void _openEditDialog([Achievement? existing]) {
    final isEditing = existing != null;
    final item = existing != null ? existing : Achievement();

    final titleCtrl = TextEditingController(text: item.title);
    final dateCtrl = TextEditingController(text: item.date);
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
                    Text(isEditing ? 'Edit Award/Achievement 🏆' : 'Add Award/Achievement 🏆', style: AppTypography.titleLarge(isDark: isDark)),
                    const SizedBox(height: 12),
                    AppTextField(label: 'Award / Achievement Title *', hint: 'e.g. Employee of the Year 2023', controller: titleCtrl),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () async {
                        final iso = await MonthYearPicker.show(context, initialIsoDate: dateCtrl.text);
                        if (iso != null) setModalState(() => dateCtrl.text = iso);
                      },
                      child: AbsorbPointer(
                        child: AppTextField(
                          label: 'Date',
                          hint: 'Select month/year',
                          controller: TextEditingController(text: DateFormatter.formatMonthYear(dateCtrl.text)),
                          suffixIcon: const Icon(Icons.calendar_month, size: 20),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    AppTextField(label: 'Short Description', hint: 'e.g. Awarded for leading project delivery', controller: descCtrl, maxLines: 2),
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
                          if (titleCtrl.text.trim().isEmpty) return;
                          item.title = titleCtrl.text.trim();
                          item.date = dateCtrl.text;
                          item.description = descCtrl.text.trim();

                          final repo = context.read<ProfileRepository>();
                          final list = List<Achievement>.from(repo.achievements);
                          if (isEditing) {
                            final idx = list.indexWhere((a) => a.id == item.id);
                            if (idx >= 0) list[idx] = item;
                          } else {
                            list.add(item);
                          }
                          repo.saveAchievements(list);
                          Navigator.pop(context);
                        },
                        child: Text('Save Achievement', style: AppTypography.buttonText(color: AppColors.primary)),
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
    final achievements = context.watch<ProfileRepository>().achievements;

    return Column(
      children: [
        if (achievements.isEmpty) ...[
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Text(
              'No achievements added yet. (Optional - tap below to add one)',
              style: AppTypography.bodyMedium(isDark: isDark),
              textAlign: TextAlign.center,
            ),
          ),
        ] else ...[
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: achievements.length,
            itemBuilder: (context, index) {
              final item = achievements[index];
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
                            Text(item.title, style: AppTypography.titleMedium(isDark: isDark)),
                            if (item.description.isNotEmpty)
                              Text(item.description, style: AppTypography.bodyMedium(isDark: isDark).copyWith(fontSize: 13)),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                        onPressed: () async {
                          final confirm = await ConfirmDialog.show(context, title: 'Delete Achievement', message: 'Delete ${item.title}?');
                          if (confirm == true && mounted) {
                            final list = List<Achievement>.from(achievements)..removeWhere((a) => a.id == item.id);
                            context.read<ProfileRepository>().saveAchievements(list);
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
          label: Text('＋ Add Achievement', style: AppTypography.buttonText(color: AppColors.secondaryGold)),
        ),
      ],
    );
  }
}
