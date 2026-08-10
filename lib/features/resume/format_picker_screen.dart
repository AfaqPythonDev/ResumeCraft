import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/section_card.dart';
import '../../core/widgets/app_text_field.dart';

class FormatPickerScreen extends StatefulWidget {
  const FormatPickerScreen({super.key});

  @override
  State<FormatPickerScreen> createState() => _FormatPickerScreenState();
}

class _FormatPickerScreenState extends State<FormatPickerScreen> {
  String _selectedFormat = 'Reverse-Chronological';
  final TextEditingController _jobDescriptionController = TextEditingController();

  final List<Map<String, String>> _formats = [
    {
      'id': 'Reverse-Chronological',
      'name': 'Reverse-Chronological ⭐',
      'tag': 'Most Popular',
      'description': 'Latest experience first. Best for steady career growth and traditional roles.',
    },
    {
      'id': 'Functional',
      'name': 'Functional (Skills-Based)',
      'tag': 'Career Changers',
      'description': 'Leads with your core skills. Best for career changers or employment gaps.',
    },
    {
      'id': 'Combination',
      'name': 'Combination (Hybrid)',
      'tag': 'Best of Both',
      'description': 'Highlights top skills up top followed by work history below.',
    },
    {
      'id': 'Targeted',
      'name': 'Targeted',
      'tag': 'Tailored Role',
      'description': 'Tailored to a specific job description. Reorders and emphasizes matching keywords.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text('Select Resume Format', style: AppTypography.titleLarge(isDark: isDark)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20.0),
                children: [
                  Text('Step 1 of 2 — Format', style: AppTypography.caption(isDark: isDark).copyWith(color: AppColors.secondaryGold)),
                  const SizedBox(height: 4),
                  Text('How do you want to organize your content?', style: AppTypography.headlineMedium(isDark: isDark)),
                  const SizedBox(height: 20),

                  ..._formats.map((fmt) {
                    final isSelected = _selectedFormat == fmt['id'];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: SectionCard(
                        onTap: () => setState(() => _selectedFormat = fmt['id']!),
                        backgroundColor: isSelected
                            ? AppColors.secondaryGold.withOpacity(0.12)
                            : (isDark ? AppColors.surfaceDark : Colors.white),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Radio<String>(
                              value: fmt['id']!,
                              groupValue: _selectedFormat,
                              activeColor: AppColors.secondaryGold,
                              onChanged: (val) => setState(() => _selectedFormat = val!),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(fmt['name']!, style: AppTypography.titleMedium(isDark: isDark)),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppColors.secondaryGold,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          fmt['tag']!,
                                          style: AppTypography.caption(isDark: false).copyWith(
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(fmt['description']!, style: AppTypography.bodyMedium(isDark: isDark)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),

                  if (_selectedFormat == 'Targeted') ...[
                    const SizedBox(height: 12),
                    AppTextField(
                      label: 'Paste Job Description (Optional)',
                      hint: 'Paste the target job description to match skills and bullets...',
                      controller: _jobDescriptionController,
                      maxLines: 4,
                    ),
                  ],
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20.0),
              child: PrimaryButton(
                label: 'Continue to Templates ➔',
                onPressed: () {
                  context.push('/select-template?format=$_selectedFormat');
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
