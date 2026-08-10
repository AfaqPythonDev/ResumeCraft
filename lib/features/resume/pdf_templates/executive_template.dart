import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../../core/utils/date_formatter.dart';

Future<void> buildExecutiveTemplate(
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

  bool show(String sectionKey) => visibleSections?[sectionKey] ?? true;

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(40),
      build: (pw.Context context) {
        return [
          // Elegant Senior Header
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                (profile['full_name'] as String? ?? 'YOUR NAME').toUpperCase(),
                style: pw.TextStyle(font: fontSerifBold, fontSize: 26, color: accentColor, letterSpacing: 1.5),
              ),
              pw.SizedBox(height: 4),
              if ((profile['job_title'] as String? ?? '').isNotEmpty)
                pw.Text(
                  (profile['job_title'] as String? ?? '').toUpperCase(),
                  style: pw.TextStyle(font: fontSans, fontSize: 11, color: PdfColors.grey700, letterSpacing: 2),
                ),
              pw.SizedBox(height: 10),
              pw.Container(height: 1, color: accentColor),
              pw.SizedBox(height: 6),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  if ((profile['email'] as String? ?? '').isNotEmpty) pw.Text(profile['email'] as String, style: pw.TextStyle(font: fontSans, fontSize: 9)),
                  if ((profile['phone'] as String? ?? '').isNotEmpty) pw.Text(profile['phone'] as String, style: pw.TextStyle(font: fontSans, fontSize: 9)),
                  if ((profile['address'] as String? ?? '').isNotEmpty) pw.Text(profile['address'] as String, style: pw.TextStyle(font: fontSans, fontSize: 9)),
                ],
              ),
              pw.SizedBox(height: 10),
              pw.Container(height: 0.5, color: PdfColors.grey400),
            ],
          ),
          pw.SizedBox(height: 20),

          if (show('summary') && (profile['summary'] as String? ?? '').isNotEmpty) ...[
            pw.Text('EXECUTIVE SUMMARY', style: pw.TextStyle(font: fontSerifBold, fontSize: 12, color: accentColor, letterSpacing: 1)),
            pw.SizedBox(height: 6),
            pw.Text(profile['summary'] as String, style: pw.TextStyle(font: fontSerif, fontSize: 10.5, lineSpacing: 3)),
            pw.SizedBox(height: 16),
          ],

          if (show('experience') && experiences.isNotEmpty) ...[
            pw.Text('LEADERSHIP & EXPERIENCE', style: pw.TextStyle(font: fontSerifBold, fontSize: 12, color: accentColor, letterSpacing: 1)),
            pw.SizedBox(height: 8),
            ...experiences.map((exp) {
              final bullets = (exp['bullets'] as List<dynamic>?)?.map((b) => b.toString()).toList() ?? [];
              final dateStr = DateFormatter.formatDateRange(
                startDateIso: exp['start_date'] as String?,
                endDateIso: exp['end_date'] as String?,
                isCurrent: exp['is_current'] as bool? ?? false,
              );

              return pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 14),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(exp['job_title'] as String? ?? '', style: pw.TextStyle(font: fontSerifBold, fontSize: 11.5)),
                        pw.Text(dateStr, style: pw.TextStyle(font: fontSans, fontSize: 9.5, color: PdfColors.grey700)),
                      ],
                    ),
                    pw.Text(exp['company'] as String? ?? '', style: pw.TextStyle(font: fontSerif, fontSize: 10, color: accentColor)),
                    pw.SizedBox(height: 4),
                    ...bullets.map((b) => pw.Padding(
                          padding: const pw.EdgeInsets.only(left: 8, bottom: 3),
                          child: pw.Row(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text('▪ ', style: pw.TextStyle(font: fontSans, fontSize: 9, color: accentColor)),
                              pw.Expanded(child: pw.Text(b, style: pw.TextStyle(font: fontSerif, fontSize: 9.5))),
                            ],
                          ),
                        )),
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
