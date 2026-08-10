import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/section_card.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../data/repositories/profile_repository.dart';
import '../../data/repositories/resume_repository.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final profileRepo = context.watch<ProfileRepository>();
    final resumeRepo = context.watch<ResumeRepository>();

    final user = profileRepo.userProfile;
    final firstName = user.fullName.trim().split(' ').first;
    final greetingName = firstName.isNotEmpty ? firstName : 'User';

    final completeness = profileRepo.completenessPercentage;
    final savedResumes = resumeRepo.resumes;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            profileRepo.loadLocalData();
            resumeRepo.loadLocalResumes();
          },
          child: ListView(
            padding: const EdgeInsets.all(20.0),
            children: [
              // Greeting Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hi, $greetingName 👋',
                        style: AppTypography.headlineLarge(isDark: isDark),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Ready to build your next CV?',
                        style: AppTypography.bodyMedium(isDark: isDark),
                      ),
                    ],
                  ),
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.secondaryGold,
                    child: Text(
                      greetingName.isNotEmpty ? greetingName[0].toUpperCase() : 'U',
                      style: AppTypography.titleLarge(isDark: false).copyWith(color: AppColors.primary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Profile Completeness Card
              SectionCard(
                backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
                child: Row(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 56,
                          height: 56,
                          child: CircularProgressIndicator(
                            value: completeness / 100.0,
                            strokeWidth: 5,
                            backgroundColor: isDark ? AppColors.borderDark : AppColors.borderLight,
                            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.secondaryGold),
                          ),
                        ),
                        Text(
                          '$completeness%',
                          style: AppTypography.titleMedium(isDark: isDark).copyWith(fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Profile Completeness', style: AppTypography.titleMedium(isDark: isDark)),
                          const SizedBox(height: 2),
                          Text(
                            completeness == 100
                                ? 'Your profile is 100% complete! 🎉'
                                : 'Fill missing sections for best results',
                            style: AppTypography.bodyMedium(isDark: isDark).copyWith(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    if (completeness < 100)
                      TextButton(
                        onPressed: () {
                          final firstIncomplete = profileRepo.firstIncompleteStep;
                          context.push('/wizard?step=$firstIncomplete');
                        },
                        child: Text(
                          'Complete it',
                          style: AppTypography.buttonText(color: AppColors.secondaryGold).copyWith(fontSize: 13),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Primary CTA
              PrimaryButton(
                label: '✨ Create New Resume',
                onPressed: () => context.push('/create-resume'),
              ),
              const SizedBox(height: 28),

              // My Resumes Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('My Resumes 📄', style: AppTypography.titleLarge(isDark: isDark)),
                  Text(
                    '${savedResumes.length} saved',
                    style: AppTypography.caption(isDark: isDark),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              if (savedResumes.isEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.surfaceDark : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.note_add_outlined, size: 48, color: AppColors.secondaryGold),
                      const SizedBox(height: 12),
                      Text('No Resumes Yet', style: AppTypography.titleMedium(isDark: isDark)),
                      const SizedBox(height: 4),
                      Text(
                        'Tap "Create New Resume" above to pick a style and generate your first CV!',
                        style: AppTypography.bodyMedium(isDark: isDark),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ] else ...[
                ...savedResumes.map((doc) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: SectionCard(
                      onTap: () {
                        context.push(
                          '/export-pdf?format=${doc.format}&template=${doc.template}&color=${Uri.encodeComponent(doc.accentColorHex)}',
                          extra: doc.snapshot,
                        );
                      },
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 56,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.picture_as_pdf, color: AppColors.secondaryGold, size: 24),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(doc.title, style: AppTypography.titleMedium(isDark: isDark)),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.secondaryGold.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        doc.template,
                                        style: AppTypography.caption(isDark: isDark).copyWith(
                                          color: AppColors.secondaryGold,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      doc.format,
                                      style: AppTypography.caption(isDark: isDark).copyWith(fontSize: 11),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          PopupMenuButton<String>(
                            onSelected: (val) async {
                              if (val == 'duplicate') {
                                await resumeRepo.duplicateResume(doc);
                              } else if (val == 'rename') {
                                final ctrl = TextEditingController(text: doc.title);
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Rename Resume'),
                                    content: TextField(controller: ctrl),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                                      ElevatedButton(
                                        onPressed: () {
                                          if (ctrl.text.trim().isNotEmpty) {
                                            resumeRepo.renameResume(doc.id, ctrl.text.trim());
                                          }
                                          Navigator.pop(context);
                                        },
                                        child: const Text('Rename'),
                                      ),
                                    ],
                                  ),
                                );
                              } else if (val == 'delete') {
                                final confirm = await ConfirmDialog.show(
                                  context,
                                  title: 'Delete Resume',
                                  message: 'Are you sure you want to delete ${doc.title}?',
                                );
                                if (confirm == true) {
                                  await resumeRepo.deleteResume(doc.id);
                                }
                              }
                            },
                            itemBuilder: (context) => const [
                              PopupMenuItem(value: 'duplicate', child: Row(children: [Icon(Icons.copy, size: 18), SizedBox(width: 8), Text('Duplicate')])),
                              PopupMenuItem(value: 'rename', child: Row(children: [Icon(Icons.edit, size: 18), SizedBox(width: 8), Text('Rename')])),
                              PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, color: AppColors.error, size: 18), SizedBox(width: 8), Text('Delete')])),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
