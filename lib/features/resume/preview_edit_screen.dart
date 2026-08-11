import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:printing/printing.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/app_text_field.dart';
import '../../data/repositories/profile_repository.dart';
import 'pdf_templates/pdf_builder.dart';

class PreviewEditScreen extends StatefulWidget {
  final String format;
  final String template;
  final String accentColorHex;

  const PreviewEditScreen({
    super.key,
    required this.format,
    required this.template,
    required this.accentColorHex,
  });

  @override
  State<PreviewEditScreen> createState() => _PreviewEditScreenState();
}

class _PreviewEditScreenState extends State<PreviewEditScreen> {
  late Map<String, dynamic> _resumeSnapshot;
  late Map<String, bool> _visibleSections;

  @override
  void initState() {
    super.initState();
    final profileRepo = context.read<ProfileRepository>();
    _resumeSnapshot = profileRepo.exportProfileSnapshot();
    _visibleSections = {
      'summary': true,
      'experience': true,
      'education': true,
      'skills': true,
      'certifications': true,
      'achievements': true,
      'projects': true,
      'extras': true,
    };
  }

  void _openSectionEditor(String sectionKey) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final profile = _resumeSnapshot['profile'] as Map<String, dynamic>? ?? {};

    if (sectionKey == 'summary') {
      final ctrl = TextEditingController(text: profile['summary'] as String? ?? '');
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Theme.of(context).cardColor,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        builder: (context) => Padding(
          padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(context).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Edit Summary inline', style: AppTypography.titleLarge(isDark: isDark)),
              const SizedBox(height: 12),
              AppTextField(label: 'Summary', hint: 'Summary text', controller: ctrl, maxLines: 5),
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'Update Resume Snapshot',
                onPressed: () {
                  setState(() {
                    (_resumeSnapshot['profile'] as Map<String, dynamic>)['summary'] = ctrl.text.trim();
                  });
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text('Preview & Edit', style: AppTypography.titleLarge(isDark: isDark)),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune),
            tooltip: 'Toggle Sections',
            onPressed: () {
              showModalBottomSheet(
                context: context,
                backgroundColor: Theme.of(context).cardColor,
                shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
                builder: (context) {
                  return StatefulBuilder(
                    builder: (context, setModalState) {
                      return Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Show / Hide Sections 👁️', style: AppTypography.titleLarge(isDark: isDark)),
                            const SizedBox(height: 12),
                            ..._visibleSections.keys.map((k) {
                              return SwitchListTile(
                                title: Text(k.toUpperCase(), style: AppTypography.titleMedium(isDark: isDark)),
                                value: _visibleSections[k]!,
                                activeColor: AppColors.secondaryGold,
                                onChanged: (val) {
                                  setModalState(() => _visibleSections[k] = val);
                                  setState(() => _visibleSections[k] = val);
                                },
                              );
                            }),
                          ],
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Top Banner
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: AppColors.secondaryGold.withOpacity(0.15),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: AppColors.primary, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Look good? Check everything before we make your PDF.',
                      style: AppTypography.bodyMedium(isDark: isDark).copyWith(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),

            // Canvas PDF Preview
            Expanded(
              child: PdfPreview(
                build: (pageFormat) => PdfBuilder.buildPdf(
                  snapshot: _resumeSnapshot,
                  format: widget.format,
                  template: widget.template,
                  accentColorHex: widget.accentColorHex,
                  visibleSections: _visibleSections,
                ),
                useActions: false,
                canChangeOrientation: false,
                canChangePageFormat: false,
                canDebug: false,
              ),
            ),

            // Footer Actions
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => context.pop(),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: const Text('← Change Style'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _openSectionEditor('summary'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          icon: const Icon(Icons.edit, size: 18, color: Colors.white),
                          label: Text('Edit Inline', style: AppTypography.buttonText(color: Colors.white).copyWith(fontSize: 14)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  PrimaryButton(
                    label: '✅ Everything is correct — Make my PDF',
                    onPressed: () {
                      context.push(
                        '/export-pdf?format=${widget.format}&template=${widget.template}&color=${Uri.encodeComponent(widget.accentColorHex)}',
                        extra: _resumeSnapshot,
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
