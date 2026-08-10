import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../data/repositories/profile_repository.dart';
import '../../enhancer/content_enhancer.dart';

class Step2Summary extends StatefulWidget {
  const Step2Summary({super.key});

  @override
  State<Step2Summary> createState() => _Step2SummaryState();
}

class _Step2SummaryState extends State<Step2Summary> {
  late TextEditingController _summaryController;

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileRepository>().userProfile;
    _summaryController = TextEditingController(text: profile.summary);
  }

  void _saveCurrent() {
    final repo = context.read<ProfileRepository>();
    final updated = repo.userProfile.copyWith(summary: _summaryController.text.trim());
    repo.saveProfile(updated);
  }

  void _generateSummary() {
    final repo = context.read<ProfileRepository>();
    final profile = repo.userProfile;
    final skills = repo.skills.map((s) => s.name).toList();
    final topAchievement = repo.achievements.isNotEmpty ? repo.achievements.first.title : null;

    final variants = ContentEnhancer.generateSummaries(
      title: profile.jobTitle,
      yearsOfExperience: repo.experiences.length * 2,
      topSkills: skills,
      topAchievement: topAchievement,
    );

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('✨ Choose Summary Variant', style: AppTypography.titleLarge(isDark: isDark)),
              const SizedBox(height: 12),
              ...variants.entries.map((e) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _summaryController.text = e.value;
                        _saveCurrent();
                      });
                      Navigator.pop(context);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: isDark ? AppColors.borderDark : AppColors.borderLight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.key, style: AppTypography.titleMedium(isDark: isDark).copyWith(color: AppColors.secondaryGold)),
                          const SizedBox(height: 4),
                          Text(e.value, style: AppTypography.bodyMedium(isDark: isDark)),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: ElevatedButton.icon(
            onPressed: _generateSummary,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.secondaryGold,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            icon: const Icon(Icons.auto_awesome, size: 18, color: AppColors.primary),
            label: Text(
              'Write it for me ✨',
              style: AppTypography.buttonText(color: AppColors.primary).copyWith(fontSize: 13),
            ),
          ),
        ),
        const SizedBox(height: 12),
        AppTextField(
          label: 'Professional Summary',
          hint: 'Summarize your key achievements, years of experience, and core skills...',
          controller: _summaryController,
          maxLines: 6,
          onChanged: (_) => _saveCurrent(),
        ),
      ],
    );
  }
}
