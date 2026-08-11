import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/section_card.dart';
import '../../data/repositories/profile_repository.dart';

class MyInfoScreen extends StatelessWidget {
  const MyInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final repo = context.watch<ProfileRepository>();
    final profile = repo.userProfile;

    return Scaffold(
      appBar: AppBar(
        title: Text('My Information 📋', style: AppTypography.titleLarge(isDark: isDark)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20.0),
          children: [
            Text(
              'Enter your info once — edit anytime. All updates reflect instantly in all generated resumes!',
              style: AppTypography.bodyMedium(isDark: isDark),
            ),
            const SizedBox(height: 20),

            _buildSectionTile(
              context,
              title: 'Personal Info 👤',
              subtitle: profile.fullName.isNotEmpty ? '${profile.fullName} • ${profile.email}' : 'Tap to fill details',
              step: 1,
            ),
            _buildSectionTile(
              context,
              title: 'Professional Summary 📝',
              subtitle: profile.summary.isNotEmpty ? profile.summary : 'Not added yet',
              step: 2,
            ),
            _buildSectionTile(
              context,
              title: 'Work Experience 💼',
              subtitle: '${repo.experiences.length} entries added',
              step: 3,
            ),
            _buildSectionTile(
              context,
              title: 'Projects & Portfolio 🚀',
              subtitle: '${repo.projects.length} projects added',
              step: 4,
            ),
            _buildSectionTile(
              context,
              title: 'Education 🎓',
              subtitle: '${repo.education.length} entries added',
              step: 5,
            ),
            _buildSectionTile(
              context,
              title: 'Skills ⚡',
              subtitle: '${repo.skills.length} skills added',
              step: 6,
            ),
            _buildSectionTile(
              context,
              title: 'Certifications 📜',
              subtitle: '${repo.certifications.length} certifications added',
              step: 7,
            ),
            _buildSectionTile(
              context,
              title: 'Achievements & Awards 🏆',
              subtitle: '${repo.achievements.length} achievements added',
              step: 8,
            ),
            _buildSectionTile(
              context,
              title: 'Extras & Hobbies 🎯',
              subtitle: '${repo.languages.length} languages, ${repo.hobbies.length} hobbies',
              step: 9,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required int step,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: SectionCard(
        onTap: () => context.push('/wizard?step=$step'),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.titleMedium(isDark: isDark)),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: AppTypography.bodyMedium(isDark: isDark).copyWith(fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.secondaryGold,
              child: Icon(Icons.edit, size: 18, color: AppColors.primary),
            ),
          ],
        ),
      ),
    );
  }
}
