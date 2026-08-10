import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../../core/utils/date_formatter.dart';

Future<void> buildModernTemplate(
  pw.Document doc,
  Map<String, dynamic> snapshot,
  PdfColor accentColor,
  pw.Font fontRegular,
  pw.Font fontBold,
  Map<String, bool>? visibleSections,
) async {
  final profile = snapshot['profile'] as Map<String, dynamic>? ?? {};
  final experiences = (snapshot['experience'] as List<dynamic>?) ?? [];
  final educationList = (snapshot['education'] as List<dynamic>?) ?? [];
  final skillsList = (snapshot['skills'] as List<dynamic>?) ?? [];
  final certificationsList = (snapshot['certifications'] as List<dynamic>?) ?? [];
  final achievementsList = (snapshot['achievements'] as List<dynamic>?) ?? [];

  bool show(String sectionKey) => visibleSections?[sectionKey] ?? true;

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: pw.EdgeInsets.zero,
      build: (pw.Context context) {
        return [
          // Banner Top Header
          pw.Container(
            color: accentColor,
            padding: const pw.EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            width: double.infinity,
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      (profile['full_name'] as String? ?? 'YOUR NAME').toUpperCase(),
                      style: pw.TextStyle(font: fontBold, fontSize: 24, color: PdfColors.white),
                    ),
                    pw.SizedBox(height: 4),
                    if ((profile['job_title'] as String? ?? '').isNotEmpty)
                      pw.Text(
                        (profile['job_title'] as String? ?? '').toUpperCase(),
                        style: pw.TextStyle(font: fontRegular, fontSize: 12, color: PdfColors.grey300),
                      ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    if ((profile['email'] as String? ?? '').isNotEmpty)
                      pw.Text(profile['email'] as String, style: pw.TextStyle(font: fontRegular, fontSize: 9, color: PdfColors.white)),
                    if ((profile['phone'] as String? ?? '').isNotEmpty)
                      pw.Text(profile['phone'] as String, style: pw.TextStyle(font: fontRegular, fontSize: 9, color: PdfColors.white)),
                    if ((profile['address'] as String? ?? '').isNotEmpty)
                      pw.Text(profile['address'] as String, style: pw.TextStyle(font: fontRegular, fontSize: 9, color: PdfColors.white)),
                  ],
                ),
              ],
            ),
          ),

          // Main Body Padding
          pw.Padding(
            padding: const pw.EdgeInsets.all(28),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Left Column (70%)
                pw.Expanded(
                  flex: 7,
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      if (show('summary') && (profile['summary'] as String? ?? '').isNotEmpty) ...[
                        _buildSectionHeader('PROFILE SUMMARY', fontBold, accentColor),
                        pw.Text(profile['summary'] as String, style: pw.TextStyle(font: fontRegular, fontSize: 9.5, lineSpacing: 2)),
                        pw.SizedBox(height: 14),
                      ],
                      if (show('experience') && experiences.isNotEmpty) ...[
                        _buildSectionHeader('WORK EXPERIENCE', fontBold, accentColor),
                        ...experiences.map((exp) {
                          final jobTitle = exp['job_title'] as String? ?? '';
                          final company = exp['company'] as String? ?? '';
                          final startDate = exp['start_date'] as String? ?? '';
                          final endDate = exp['end_date'] as String? ?? '';
                          final isCurrent = exp['is_current'] as bool? ?? false;
                          final bullets = (exp['bullets'] as List<dynamic>?)?.map((b) => b.toString()).toList() ?? [];

                          final dateStr = DateFormatter.formatDateRange(
                            startDateIso: startDate,
                            endDateIso: endDate,
                            isCurrent: isCurrent,
                          );

                          return pw.Container(
                            margin: const pw.EdgeInsets.only(bottom: 10),
                            child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                pw.Row(
                                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                                  children: [
                                    pw.Text('$jobTitle @ $company', style: pw.TextStyle(font: fontBold, fontSize: 10)),
                                    pw.Text(dateStr, style: pw.TextStyle(font: fontBold, fontSize: 8.5, color: accentColor)),
                                  ],
                                ),
                                pw.SizedBox(height: 3),
                                ...bullets.map((b) => pw.Padding(
                                      padding: const pw.EdgeInsets.only(left: 6, bottom: 2),
                                      child: pw.Row(
                                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                                        children: [
                                          pw.Text('› ', style: pw.TextStyle(font: fontBold, fontSize: 10, color: accentColor)),
                                          pw.Expanded(child: pw.Text(b, style: pw.TextStyle(font: fontRegular, fontSize: 9))),
                                        ],
                                      ),
                                    )),
                              ],
                            ),
                          );
                        }),
                      ],
                    ],
                  ),
                ),
                pw.SizedBox(width: 20),

                // Right Column (30%)
                pw.Expanded(
                  flex: 3,
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      if (show('skills') && skillsList.isNotEmpty) ...[
                        _buildSectionHeader('SKILLS', fontBold, accentColor),
                        ...skillsList.map((s) => pw.Container(
                              margin: const pw.EdgeInsets.only(bottom: 4),
                              padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                              decoration: pw.BoxDecoration(
                                color: PdfColors.grey200,
                                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
                              ),
                              child: pw.Text(s['name'] as String? ?? '', style: pw.TextStyle(font: fontBold, fontSize: 8.5)),
                            )),
                        pw.SizedBox(height: 14),
                      ],
                      if (show('education') && educationList.isNotEmpty) ...[
                        _buildSectionHeader('EDUCATION', fontBold, accentColor),
                        ...educationList.map((edu) {
                          return pw.Container(
                            margin: const pw.EdgeInsets.only(bottom: 6),
                            child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                pw.Text(edu['degree'] as String? ?? '', style: pw.TextStyle(font: fontBold, fontSize: 9)),
                                pw.Text(edu['institution'] as String? ?? '', style: pw.TextStyle(font: fontRegular, fontSize: 8.5, color: PdfColors.grey700)),
                              ],
                            ),
                          );
                        }),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ];
      },
    ),
  );
}

pw.Widget _buildSectionHeader(String title, pw.Font fontBold, PdfColor color) {
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(title, style: pw.TextStyle(font: fontBold, fontSize: 10.5, color: color)),
      pw.SizedBox(height: 2),
      pw.Container(height: 1.5, color: color),
      pw.SizedBox(height: 6),
    ],
  );
}
