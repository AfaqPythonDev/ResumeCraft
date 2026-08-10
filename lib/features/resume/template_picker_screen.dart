import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/primary_button.dart';

class TemplatePickerScreen extends StatefulWidget {
  final String format;
  const TemplatePickerScreen({super.key, required this.format});

  @override
  State<TemplatePickerScreen> createState() => _TemplatePickerScreenState();
}

class _TemplatePickerScreenState extends State<TemplatePickerScreen> {
  String _selectedTemplate = 'ATS-Friendly';
  Color _selectedColor = AppColors.primary;

  final List<Map<String, String>> _templates = [
    {
      'id': 'ATS-Friendly',
      'name': 'ATS-Friendly ⭐',
      'tag': 'Recruiter Safe',
      'desc': 'Single column, clean formatting, zero graphics. Maximum machine readability.',
    },
    {
      'id': 'Modern',
      'name': 'Modern',
      'tag': 'Clean Sidebar',
      'desc': 'Two-column design with a distinct color banner header and sidebar section.',
    },
    {
      'id': 'Professional',
      'name': 'Professional / Corporate',
      'tag': 'Classic Serif',
      'desc': 'Elegant Lora serif headings, ruled section dividers, conservative tone.',
    },
    {
      'id': 'Creative',
      'name': 'Creative / Infographic',
      'tag': 'Visual Accent',
      'desc': 'Timeline visuals, skill chips, bold accent blocks, photo supported.',
    },
    {
      'id': 'Executive',
      'name': 'Executive',
      'tag': 'Senior Level',
      'desc': 'Spacious layout, gold hairline accents, authoritative typography.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text('Select Template Style', style: AppTypography.titleLarge(isDark: isDark)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20.0),
                children: [
                  Text('Step 2 of 2 — Template', style: AppTypography.caption(isDark: isDark).copyWith(color: AppColors.secondaryGold)),
                  const SizedBox(height: 4),
                  Text('Choose a design style & accent color', style: AppTypography.headlineMedium(isDark: isDark)),
                  const SizedBox(height: 16),

                  // Color Accent Swatches
                  Text('Accent Color', style: AppTypography.titleMedium(isDark: isDark).copyWith(fontSize: 14)),
                  const SizedBox(height: 8),
                  Row(
                    children: AppColors.templateSwatches.map((color) {
                      final isSelected = _selectedColor == color;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedColor = color),
                        child: Container(
                          margin: const EdgeInsets.only(right: 12),
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: isSelected
                                ? Border.all(color: AppColors.secondaryGold, width: 3)
                                : Border.all(color: Colors.transparent),
                          ),
                          child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 20) : null,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // Template Cards
                  ..._templates.map((tpl) {
                    final isSelected = _selectedTemplate == tpl['id'];
                    return GestureDetector(
                      onTap: () => setState(() => _selectedTemplate = tpl['id']!),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.surfaceDark : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected ? AppColors.secondaryGold : (isDark ? AppColors.borderDark : AppColors.borderLight),
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 50,
                              height: 70,
                              decoration: BoxDecoration(
                                color: _selectedColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: _selectedColor),
                              ),
                              child: Icon(Icons.description, color: _selectedColor, size: 28),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(child: Text(tpl['name']!, style: AppTypography.titleMedium(isDark: isDark))),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppColors.secondaryGold,
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          tpl['tag']!,
                                          style: AppTypography.caption(isDark: false).copyWith(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(tpl['desc']!, style: AppTypography.bodyMedium(isDark: isDark).copyWith(fontSize: 13)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20.0),
              child: PrimaryButton(
                label: 'Generate & Preview Resume 🚀',
                onPressed: () {
                  final hex = '#${_selectedColor.value.toRadixString(16).substring(2)}';
                  context.push('/preview-edit?format=${widget.format}&template=$_selectedTemplate&color=${Uri.encodeComponent(hex)}');
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
