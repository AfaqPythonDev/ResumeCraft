import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/month_year_picker.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/education.dart';
import '../../../data/repositories/profile_repository.dart';

class Step4Education extends StatefulWidget {
  const Step4Education({super.key});

  @override
  State<Step4Education> createState() => _Step4EducationState();
}

class _Step4EducationState extends State<Step4Education> {
  void _openEditDialog([Education? existing]) {
    final isEditing = existing != null;
    final edu = existing != null ? existing.copyWith() : Education();

    final degreeCtrl = TextEditingController(text: edu.degree);
    final institutionCtrl = TextEditingController(text: edu.institution);
    final locationCtrl = TextEditingController(text: edu.location);
    final startDateCtrl = TextEditingController(text: edu.startDate);
    final endDateCtrl = TextEditingController(text: edu.endDate);
    final gpaCtrl = TextEditingController(text: edu.gpa);
    bool isCurrent = edu.isCurrent;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isEditing ? 'Edit Education 🎓' : 'Add Education 🎓',
                          style: AppTypography.titleLarge(isDark: isDark),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      label: 'Degree / Certificate *',
                      hint: 'e.g. B.S. Computer Science',
                      controller: degreeCtrl,
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      label: 'Institution / School *',
                      hint: 'e.g. Stanford University',
                      controller: institutionCtrl,
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      label: 'Location',
                      hint: 'e.g. Stanford, CA',
                      controller: locationCtrl,
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              final iso = await MonthYearPicker.show(context, initialIsoDate: startDateCtrl.text);
                              if (iso != null) setModalState(() => startDateCtrl.text = iso);
                            },
                            child: AbsorbPointer(
                              child: AppTextField(
                                label: 'Start Date *',
                                hint: 'Select month/year',
                                controller: TextEditingController(
                                  text: DateFormatter.formatMonthYear(startDateCtrl.text),
                                ),
                                suffixIcon: const Icon(Icons.calendar_month, size: 20),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: isCurrent
                              ? const SizedBox()
                              : GestureDetector(
                                  onTap: () async {
                                    final iso = await MonthYearPicker.show(context, initialIsoDate: endDateCtrl.text);
                                    if (iso != null) setModalState(() => endDateCtrl.text = iso);
                                  },
                                  child: AbsorbPointer(
                                    child: AppTextField(
                                      label: 'End Date',
                                      hint: 'Select month/year',
                                      controller: TextEditingController(
                                        text: DateFormatter.formatMonthYear(endDateCtrl.text),
                                      ),
                                      suffixIcon: const Icon(Icons.calendar_month, size: 20),
                                    ),
                                  ),
                                ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('Currently studying here', style: AppTypography.bodyMedium(isDark: isDark)),
                      activeColor: AppColors.secondaryGold,
                      value: isCurrent,
                      onChanged: (val) => setModalState(() => isCurrent = val),
                    ),
                    const SizedBox(height: 8),

                    AppTextField(
                      label: 'Grade / GPA (Optional)',
                      hint: 'e.g. 3.8 / 4.0',
                      controller: gpaCtrl,
                    ),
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
                          if (degreeCtrl.text.trim().isEmpty || institutionCtrl.text.trim().isEmpty) return;
                          edu.degree = degreeCtrl.text.trim();
                          edu.institution = institutionCtrl.text.trim();
                          edu.location = locationCtrl.text.trim();
                          edu.startDate = startDateCtrl.text;
                          edu.endDate = isCurrent ? '' : endDateCtrl.text;
                          edu.isCurrent = isCurrent;
                          edu.gpa = gpaCtrl.text.trim();

                          final repo = context.read<ProfileRepository>();
                          final list = List<Education>.from(repo.education);
                          if (isEditing) {
                            final idx = list.indexWhere((e) => e.id == edu.id);
                            if (idx >= 0) list[idx] = edu;
                          } else {
                            list.add(edu);
                          }
                          repo.saveEducation(list);
                          Navigator.pop(context);
                        },
                        child: Text('Save Education', style: AppTypography.buttonText(color: AppColors.primary)),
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
    final educationList = context.watch<ProfileRepository>().education;

    return Column(
      children: [
        if (educationList.isEmpty) ...[
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Text(
              'No education entries added yet. Tap below to add your degree or school!',
              style: AppTypography.bodyMedium(isDark: isDark),
              textAlign: TextAlign.center,
            ),
          ),
        ] else ...[
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: educationList.length,
            itemBuilder: (context, index) {
              final edu = educationList[index];
              final dateStr = DateFormatter.formatDateRange(
                startDateIso: edu.startDate,
                endDateIso: edu.endDate,
                isCurrent: edu.isCurrent,
              );

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                child: SectionCard(
                  onTap: () => _openEditDialog(edu),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(edu.degree, style: AppTypography.titleMedium(isDark: isDark)),
                            Text('${edu.institution} • $dateStr', style: AppTypography.bodyMedium(isDark: isDark).copyWith(fontSize: 13)),
                            if (edu.gpa.isNotEmpty)
                              Text('GPA: ${edu.gpa}', style: AppTypography.caption(isDark: isDark).copyWith(color: AppColors.secondaryGold)),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                        onPressed: () async {
                          final confirm = await ConfirmDialog.show(
                            context,
                            title: 'Delete Education',
                            message: 'Are you sure you want to remove ${edu.degree}?',
                          );
                          if (confirm == true && mounted) {
                            final list = List<Education>.from(educationList);
                            list.removeWhere((e) => e.id == edu.id);
                            context.read<ProfileRepository>().saveEducation(list);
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
          label: Text('＋ Add Education', style: AppTypography.buttonText(color: AppColors.secondaryGold)),
        ),
      ],
    );
  }
}
