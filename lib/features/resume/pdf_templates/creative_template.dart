import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../../core/utils/date_formatter.dart';

Future<void> buildCreativeTemplate(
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

  bool show(String sectionKey) => visibleSections?[sectionKey] ?? true;

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(28),
      build: (pw.Context context) {
        return [
          // Header Card Box
          pw.Container(
            padding: const pw.EdgeInsets.all(20),
            decoration: pw.BoxDecoration(
              color: PdfColors.grey100,
              border: pw.Border(left: pw.BorderSide(color: accentColor, width: 6)),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      profile['full_name'] as String? ?? 'YOUR NAME',
                      style: pw.TextStyle(font: fontBold, fontSize: 22, color: accentColor),
                    ),
                    if ((profile['job_title'] as String? ?? '').isNotEmpty)
                      pw.Text(
                        profile['job_title'] as String,
                        style: pw.TextStyle(font: fontBold, fontSize: 11, color: PdfColors.grey800),
                      ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    if ((profile['email'] as String? ?? '').isNotEmpty)
                      pw.Text(profile['email'] as String, style: pw.TextStyle(font: fontRegular, fontSize: 9)),
                    if ((profile['phone'] as String? ?? '').isNotEmpty)
                      pw.Text(profile['phone'] as String, style: pw.TextStyle(font: fontRegular, fontSize: 9)),
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 16),

          if (show('summary') && (profile['summary'] as String? ?? '').isNotEmpty) ...[
            pw.Text('ABOUT ME', style: pw.TextStyle(font: fontBold, fontSize: 11, color: accentColor)),
            pw.SizedBox(height: 4),
            pw.Text(profile['summary'] as String, style: pw.TextStyle(font: fontRegular, fontSize: 9.5)),
            pw.SizedBox(height: 14),
          ],

          if (show('experience') && experiences.isNotEmpty) ...[
            pw.Text('CAREER TIMELINE', style: pw.TextStyle(font: fontBold, fontSize: 11, color: accentColor)),
            pw.SizedBox(height: 6),
            ...experiences.map((exp) {
              final bullets = (exp['bullets'] as List<dynamic>?)?.map((b) => b.toString()).toList() ?? [];
              final dateStr = DateFormatter.formatDateRange(
                startDateIso: exp['start_date'] as String?,
                endDateIso: exp['end_date'] as String?,
                isCurrent: exp['is_current'] as bool? ?? false,
              );
              return pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 10),
                padding: const pw.EdgeInsets.only(left: 10),
                decoration: pw.BoxDecoration(
                  border: pw.Border(left: pw.BorderSide(color: accentColor, width: 2)),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('${exp['job_title']} | ${exp['company']}', style: pw.TextStyle(font: fontBold, fontSize: 10)),
                        pw.Text(dateStr, style: pw.TextStyle(font: fontRegular, fontSize: 8.5, color: accentColor)),
                      ],
                    ),
                    pw.SizedBox(height: 3),
                    ...bullets.map((b) => pw.Text('• $b', style: pw.TextStyle(font: fontRegular, fontSize: 9))),
                  ],
                ),
              );
            }),
            pw.SizedBox(height: 12),
          ],

          if (show('skills') && skillsList.isNotEmpty) ...[
            pw.Text('KEY SKILLS & STRENGTHS', style: pw.TextStyle(font: fontBold, fontSize: 11, color: accentColor)),
            pw.SizedBox(height: 6),
            pw.Wrap(
              spacing: 6,
              runSpacing: 6,
              children: skillsList.map((s) {
                return pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: pw.BoxDecoration(
                    color: accentColor,
                    borderRadius: const pw.BorderRadius.all(pw.Radius.circular(12)),
                  ),
                  child: pw.Text(
                    s['name'] as String? ?? '',
                    style: pw.TextStyle(font: fontBold, fontSize: 8.5, color: PdfColors.white),
                  ),
                );
              }).toList(),
            ),
          ],
        ];
      },
    ),
  );
}
