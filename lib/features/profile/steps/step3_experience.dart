import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/month_year_picker.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/experience.dart';
import '../../../data/repositories/profile_repository.dart';
import '../../enhancer/content_enhancer.dart';

class Step3Experience extends StatefulWidget {
  const Step3Experience({super.key});

  @override
  State<Step3Experience> createState() => _Step3ExperienceState();
}

class _Step3ExperienceState extends State<Step3Experience> {
  void _openEditDialog([WorkExperience? existing]) {
    final isEditing = existing != null;
    final exp = existing != null ? existing.copyWith() : WorkExperience();

    final titleCtrl = TextEditingController(text: exp.jobTitle);
    final companyCtrl = TextEditingController(text: exp.company);
    final locationCtrl = TextEditingController(text: exp.location);
    final startDateCtrl = TextEditingController(text: exp.startDate);
    final endDateCtrl = TextEditingController(text: exp.endDate);
    bool isCurrent = exp.isCurrent;
    List<String> bullets = List.from(exp.bullets.isEmpty ? [''] : exp.bullets);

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
                          isEditing ? 'Edit Experience 💼' : 'Add Experience 💼',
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
                      label: 'Job Title *',
                      hint: 'e.g. Lead Developer',
                      controller: titleCtrl,
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      label: 'Company Name *',
                      hint: 'e.g. Acme Corp',
                      controller: companyCtrl,
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      label: 'Location',
                      hint: 'e.g. San Francisco, CA',
                      controller: locationCtrl,
                    ),
                    const SizedBox(height: 12),

                    // Date pickers
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              final iso = await MonthYearPicker.show(context, initialIsoDate: startDateCtrl.text);
                              if (iso != null) {
                                setModalState(() => startDateCtrl.text = iso);
                              }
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
                                    if (iso != null) {
                                      setModalState(() => endDateCtrl.text = iso);
                                    }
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
                      title: Text(
                        'I currently work here',
                        style: AppTypography.bodyMedium(isDark: isDark),
                      ),
                      activeColor: AppColors.secondaryGold,
                      value: isCurrent,
                      onChanged: (val) => setModalState(() => isCurrent = val),
                    ),
                    const SizedBox(height: 12),

                    // Responsibilities Bullets
                    Text(
                      'Responsibilities & Accomplishments',
                      style: AppTypography.titleMedium(isDark: isDark).copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: 6),
                    ...List.generate(bullets.length, (bIdx) {
                      final bCtrl = TextEditingController(text: bullets[bIdx]);
                      final hasNumbers = ContentEnhancer.hasQuantifier(bullets[bIdx]);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: bCtrl,
                                    onChanged: (v) => bullets[bIdx] = v,
                                    style: AppTypography.bodyMedium(isDark: isDark),
                                    decoration: InputDecoration(
                                      hintText: 'Bullet point ${bIdx + 1}',
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.auto_awesome, color: AppColors.secondaryGold, size: 20),
                                  tooltip: 'Polish Bullet',
                                  onPressed: () {
                                    final enhanced = ContentEnhancer.enhanceBullet(bCtrl.text);
                                    setModalState(() {
                                      bCtrl.text = enhanced;
                                      bullets[bIdx] = enhanced;
                                    });
                                  },
                                ),
                                if (bullets.length > 1)
                                  IconButton(
                                    icon: const Icon(Icons.remove_circle_outline, color: AppColors.error, size: 20),
                                    onPressed: () => setModalState(() => bullets.removeAt(bIdx)),
                                  ),
                              ],
                            ),
                            if (!hasNumbers && bullets[bIdx].isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(left: 4, top: 2),
                                child: Text(
                                  '💡 Tip: Add numbers/percentages to stand out',
                                  style: AppTypography.caption(isDark: isDark).copyWith(color: AppColors.secondaryGold, fontSize: 11),
                                ),
                              ),
                          ],
                        ),
                      );
                    }),
                    if (bullets.length < 6)
                      TextButton.icon(
                        onPressed: () => setModalState(() => bullets.add('')),
                        icon: const Icon(Icons.add, size: 18),
                        label: Text('Add Bullet', style: AppTypography.buttonText(color: AppColors.secondaryGold).copyWith(fontSize: 13)),
                      ),
                    const SizedBox(height: 20),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.secondaryGold,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          if (titleCtrl.text.trim().isEmpty || companyCtrl.text.trim().isEmpty) return;
                          exp.jobTitle = titleCtrl.text.trim();
                          exp.company = companyCtrl.text.trim();
                          exp.location = locationCtrl.text.trim();
                          exp.startDate = startDateCtrl.text;
                          exp.endDate = isCurrent ? '' : endDateCtrl.text;
                          exp.isCurrent = isCurrent;
                          exp.bullets = bullets.where((b) => b.trim().isNotEmpty).toList();

                          final repo = context.read<ProfileRepository>();
                          final list = List<WorkExperience>.from(repo.experiences);
                          if (isEditing) {
                            final idx = list.indexWhere((e) => e.id == exp.id);
                            if (idx >= 0) list[idx] = exp;
                          } else {
                            list.add(exp);
                          }
                          repo.saveExperiences(list);
                          Navigator.pop(context);
                        },
                        child: Text('Save Experience', style: AppTypography.buttonText(color: AppColors.primary)),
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
    final experiences = context.watch<ProfileRepository>().experiences;

    return Column(
      children: [
        if (experiences.isEmpty) ...[
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Text(
              'No experience entries added yet. Tap below to add your first job!',
              style: AppTypography.bodyMedium(isDark: isDark),
              textAlign: TextAlign.center,
            ),
          ),
        ] else ...[
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: experiences.length,
            onReorder: (oldIdx, newIdx) {
              if (newIdx > oldIdx) newIdx -= 1;
              final list = List<WorkExperience>.from(experiences);
              final item = list.removeAt(oldIdx);
              list.insert(newIdx, item);
              context.read<ProfileRepository>().saveExperiences(list);
            },
            itemBuilder: (context, index) {
              final exp = experiences[index];
              final dateStr = DateFormatter.formatDateRange(
                startDateIso: exp.startDate,
                endDateIso: exp.endDate,
                isCurrent: exp.isCurrent,
              );

              return Container(
                key: ValueKey(exp.id),
                margin: const EdgeInsets.only(bottom: 12),
                child: SectionCard(
                  onTap: () => _openEditDialog(exp),
                  child: Row(
                    children: [
                      const Icon(Icons.drag_indicator, color: AppColors.textSecondaryLight),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(exp.jobTitle, style: AppTypography.titleMedium(isDark: isDark)),
                            Text('${exp.company} • $dateStr', style: AppTypography.bodyMedium(isDark: isDark).copyWith(fontSize: 13)),
                            if (exp.bullets.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                '${exp.bullets.length} bullet accomplishments',
                                style: AppTypography.caption(isDark: isDark).copyWith(color: AppColors.secondaryGold),
                              ),
                            ],
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                        onPressed: () async {
                          final confirm = await ConfirmDialog.show(
                            context,
                            title: 'Delete Experience',
                            message: 'Are you sure you want to remove ${exp.jobTitle}?',
                          );
                          if (confirm == true && mounted) {
                            final list = List<WorkExperience>.from(experiences);
                            list.removeWhere((e) => e.id == exp.id);
                            context.read<ProfileRepository>().saveExperiences(list);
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
          label: Text('＋ Add Experience', style: AppTypography.buttonText(color: AppColors.secondaryGold)),
        ),
      ],
    );
  }
}
