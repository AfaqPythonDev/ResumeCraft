import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/month_year_picker.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/certification.dart';
import '../../../data/repositories/profile_repository.dart';

class Step6Certifications extends StatefulWidget {
  const Step6Certifications({super.key});

  @override
  State<Step6Certifications> createState() => _Step6CertificationsState();
}

class _Step6CertificationsState extends State<Step6Certifications> {
  void _openEditDialog([Certification? existing]) {
    final isEditing = existing != null;
    final cert = existing != null ? existing : Certification();

    final nameCtrl = TextEditingController(text: cert.name);
    final orgCtrl = TextEditingController(text: cert.issuingOrganization);
    final issueDateCtrl = TextEditingController(text: cert.issueDate);
    final urlCtrl = TextEditingController(text: cert.credentialUrl);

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
                    Text(isEditing ? 'Edit Certification 📜' : 'Add Certification 📜', style: AppTypography.titleLarge(isDark: isDark)),
                    const SizedBox(height: 12),
                    AppTextField(label: 'Certification Name *', hint: 'e.g. AWS Certified Solutions Architect', controller: nameCtrl),
                    const SizedBox(height: 12),
                    AppTextField(label: 'Issuing Organization', hint: 'e.g. Amazon Web Services', controller: orgCtrl),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () async {
                        final iso = await MonthYearPicker.show(context, initialIsoDate: issueDateCtrl.text);
                        if (iso != null) setModalState(() => issueDateCtrl.text = iso);
                      },
                      child: AbsorbPointer(
                        child: AppTextField(
                          label: 'Issue Date',
                          hint: 'Select month/year',
                          controller: TextEditingController(text: DateFormatter.formatMonthYear(issueDateCtrl.text)),
                          suffixIcon: const Icon(Icons.calendar_month, size: 20),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    AppTextField(label: 'Credential URL / ID', hint: 'e.g. aws.amazon.com/verify/...', controller: urlCtrl),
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
                          cert.name = nameCtrl.text.trim();
                          cert.issuingOrganization = orgCtrl.text.trim();
                          cert.issueDate = issueDateCtrl.text;
                          cert.credentialUrl = urlCtrl.text.trim();

                          final repo = context.read<ProfileRepository>();
                          final list = List<Certification>.from(repo.certifications);
                          if (isEditing) {
                            final idx = list.indexWhere((c) => c.id == cert.id);
                            if (idx >= 0) list[idx] = cert;
                          } else {
                            list.add(cert);
                          }
                          repo.saveCertifications(list);
                          Navigator.pop(context);
                        },
                        child: Text('Save Certification', style: AppTypography.buttonText(color: AppColors.primary)),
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
    final certifications = context.watch<ProfileRepository>().certifications;

    return Column(
      children: [
        if (certifications.isEmpty) ...[
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Text(
              'No certifications added yet. (Optional - tap below to add one)',
              style: AppTypography.bodyMedium(isDark: isDark),
              textAlign: TextAlign.center,
            ),
          ),
        ] else ...[
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: certifications.length,
            itemBuilder: (context, index) {
              final cert = certifications[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                child: SectionCard(
                  onTap: () => _openEditDialog(cert),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(cert.name, style: AppTypography.titleMedium(isDark: isDark)),
                            if (cert.issuingOrganization.isNotEmpty)
                              Text(cert.issuingOrganization, style: AppTypography.bodyMedium(isDark: isDark).copyWith(fontSize: 13)),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                        onPressed: () async {
                          final confirm = await ConfirmDialog.show(context, title: 'Delete Certification', message: 'Delete ${cert.name}?');
                          if (confirm == true && mounted) {
                            final list = List<Certification>.from(certifications)..removeWhere((c) => c.id == cert.id);
                            context.read<ProfileRepository>().saveCertifications(list);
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
          label: Text('＋ Add Certification', style: AppTypography.buttonText(color: AppColors.secondaryGold)),
        ),
      ],
    );
  }
}
