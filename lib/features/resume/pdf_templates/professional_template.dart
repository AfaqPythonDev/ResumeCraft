import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../../core/utils/date_formatter.dart';

Future<void> buildProfessionalTemplate(
  pw.Document doc,
  Map<String, dynamic> snapshot,
  PdfColor accentColor,
  pw.Font fontSerif,
  pw.Font fontSerifBold,
  pw.Font fontSans,
  Map<String, bool>? visibleSections,
) async {
  final profile = snapshot['profile'] as Map<String, dynamic>? ?? {};
  final experiences = (snapshot['experience'] as List<dynamic>?) ?? [];
  final educationList = (snapshot['education'] as List<dynamic>?) ?? [];
  final skillsList = (snapshot['skills'] as List<dynamic>?) ?? [];
  final certificationsList = (snapshot['certifications'] as List<dynamic>?) ?? [];

  bool show(String sectionKey) => visibleSections?[sectionKey] ?? true;

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
      build: (pw.Context context) {
        return [
          // Professional Serif Header
          pw.Center(
            child: pw.Column(
              children: [
                pw.Text(
                  profile['full_name'] as String? ?? 'YOUR NAME',
                  style: pw.TextStyle(font: fontSerifBold, fontSize: 24, color: accentColor),
                ),
                pw.SizedBox(height: 4),
                if ((profile['job_title'] as String? ?? '').isNotEmpty)
                  pw.Text(
                    profile['job_title'] as String,
                    style: pw.TextStyle(font: fontSerif, fontSize: 12, color: PdfColors.grey800),
                  ),
                pw.SizedBox(height: 8),
                pw.Container(width: 80, height: 1.5, color: accentColor),
                pw.SizedBox(height: 8),
                pw.Text(
                  [
                    if ((profile['email'] as String? ?? '').isNotEmpty) profile['email'],
                    if ((profile['phone'] as String? ?? '').isNotEmpty) profile['phone'],
                    if ((profile['address'] as String? ?? '').isNotEmpty) profile['address'],
                    if ((profile['linkedin'] as String? ?? '').isNotEmpty) profile['linkedin'],
                  ].join(' • '),
                  style: pw.TextStyle(font: fontSans, fontSize: 9, color: PdfColors.grey700),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 18),

          if (show('summary') && (profile['summary'] as String? ?? '').isNotEmpty) ...[
            _buildSerifSectionHeader('EXECUTIVE SUMMARY', fontSerifBold, accentColor),
            pw.Text(profile['summary'] as String, style: pw.TextStyle(font: fontSerif, fontSize: 10, lineSpacing: 2.5)),
            pw.SizedBox(height: 14),
          ],

          if (show('experience') && experiences.isNotEmpty) ...[
            _buildSerifSectionHeader('PROFESSIONAL EXPERIENCE', fontSerifBold, accentColor),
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
                        pw.Text(jobTitle, style: pw.TextStyle(font: fontSerifBold, fontSize: 11)),
                        pw.Text(dateStr, style: pw.TextStyle(font: fontSans, fontSize: 9, color: PdfColors.grey700)),
                      ],
                    ),
                    pw.Text(company, style: pw.TextStyle(font: fontSerif, fontSize: 10, color: accentColor)),
                    pw.SizedBox(height: 4),
                    ...bullets.map((b) => pw.Padding(
                          padding: const pw.EdgeInsets.only(left: 8, bottom: 2),
                          child: pw.Row(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text('– ', style: pw.TextStyle(font: fontSans, fontSize: 9)),
                              pw.Expanded(child: pw.Text(b, style: pw.TextStyle(font: fontSans, fontSize: 9.5))),
                            ],
                          ),
                        )),
                  ],
                ),
              );
            }),
            pw.SizedBox(height: 10),
          ],

          if (show('education') && educationList.isNotEmpty) ...[
            _buildSerifSectionHeader('EDUCATION & CREDENTIALS', fontSerifBold, accentColor),
            ...educationList.map((edu) {
              return pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 6),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('${edu['degree']}, ${edu['institution']}', style: pw.TextStyle(font: fontSerifBold, fontSize: 10)),
                    pw.Text(DateFormatter.formatDateRange(startDateIso: edu['start_date'] as String?, endDateIso: edu['end_date'] as String?, isCurrent: edu['is_current'] as bool? ?? false), style: pw.TextStyle(font: fontSans, fontSize: 9)),
                  ],
                ),
              );
            }),
          ],
        ];
      },
    ),
  );
}

pw.Widget _buildSerifSectionHeader(String title, pw.Font fontSerifBold, PdfColor color) {
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(title, style: pw.TextStyle(font: fontSerifBold, fontSize: 12, color: color)),
      pw.SizedBox(height: 3),
      pw.Container(height: 1, color: color),
      pw.SizedBox(height: 8),
    ],
  );
}
