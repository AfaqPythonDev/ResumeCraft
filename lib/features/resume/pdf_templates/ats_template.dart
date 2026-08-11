import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../../core/utils/date_formatter.dart';

Future<void> buildAtsTemplate(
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
  final projectsList = (snapshot['projects'] as List<dynamic>?) ?? [];
  final languagesList = (snapshot['languages'] as List<dynamic>?) ?? [];
  final hobbiesList = (snapshot['hobbies'] as List<dynamic>?) ?? [];

  bool show(String sectionKey) => visibleSections?[sectionKey] ?? true;

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      build: (pw.Context context) {
        return [
          // Header
          pw.Center(
            child: pw.Column(
              children: [
                pw.Text(
                  (profile['full_name'] as String? ?? 'YOUR NAME').toUpperCase(),
                  style: pw.TextStyle(font: fontBold, fontSize: 22, color: PdfColors.black),
                ),
                pw.SizedBox(height: 4),
                if ((profile['job_title'] as String? ?? '').isNotEmpty)
                  pw.Text(
                    (profile['job_title'] as String? ?? '').toUpperCase(),
                    style: pw.TextStyle(font: fontBold, fontSize: 11, color: accentColor),
                  ),
                pw.SizedBox(height: 6),
                pw.Text(
                  [
                    if ((profile['email'] as String? ?? '').isNotEmpty) profile['email'],
                    if ((profile['phone'] as String? ?? '').isNotEmpty) profile['phone'],
                    if ((profile['address'] as String? ?? '').isNotEmpty) profile['address'],
                    if ((profile['linkedin'] as String? ?? '').isNotEmpty) profile['linkedin'],
                    if ((profile['website'] as String? ?? '').isNotEmpty) profile['website'],
                  ].join(' | '),
                  style: pw.TextStyle(font: fontRegular, fontSize: 9, color: PdfColors.grey800),
                  textAlign: pw.TextAlign.center,
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 14),

          // Summary Section
          if (show('summary') && (profile['summary'] as String? ?? '').isNotEmpty) ...[
            _buildSectionHeader('PROFESSIONAL SUMMARY', fontBold, accentColor),
            pw.Text(
              profile['summary'] as String,
              style: pw.TextStyle(font: fontRegular, fontSize: 10, lineSpacing: 2),
            ),
            pw.SizedBox(height: 12),
          ],

          // Experience Section
          if (show('experience') && experiences.isNotEmpty) ...[
            _buildSectionHeader('WORK EXPERIENCE', fontBold, accentColor),
            ...experiences.map((exp) {
              final jobTitle = exp['job_title'] as String? ?? '';
              final company = exp['company'] as String? ?? '';
              final location = exp['location'] as String? ?? '';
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
                        pw.Text('$jobTitle — $company', style: pw.TextStyle(font: fontBold, fontSize: 10.5)),
                        pw.Text(dateStr, style: pw.TextStyle(font: fontBold, fontSize: 9, color: PdfColors.grey700)),
                      ],
                    ),
                    if (location.isNotEmpty)
                      pw.Text(location, style: pw.TextStyle(font: fontRegular, fontSize: 9, color: PdfColors.grey700)),
                    pw.SizedBox(height: 4),
                    ...bullets.map((b) => pw.Padding(
                          padding: const pw.EdgeInsets.only(left: 8, bottom: 2),
                          child: pw.Row(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text('• ', style: pw.TextStyle(font: fontBold, fontSize: 10)),
                              pw.Expanded(
                                child: pw.Text(b, style: pw.TextStyle(font: fontRegular, fontSize: 9.5)),
                              ),
                            ],
                          ),
                        )),
                  ],
                ),
              );
            }),
            pw.SizedBox(height: 8),
          ],

          // Projects Section (Right after Experience)
          if (show('projects') && projectsList.isNotEmpty) ...[
            _buildSectionHeader('PROJECTS', fontBold, accentColor),
            ...projectsList.map((p) {
              final name = p['name'] as String? ?? '';
              final dates = p['dates'] as String? ?? '';
              final desc = p['description'] as String? ?? '';
              final link = p['link'] as String? ?? '';
              return pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 6),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Expanded(
                          child: pw.Text(name, style: pw.TextStyle(font: fontBold, fontSize: 9.5)),
                        ),
                        if (dates.isNotEmpty)
                          pw.Text(dates, style: pw.TextStyle(font: fontRegular, fontSize: 9, color: PdfColors.grey700)),
                      ],
                    ),
                    if (link.isNotEmpty)
                      pw.Text(link, style: pw.TextStyle(font: fontRegular, fontSize: 8.5, color: accentColor)),
                    if (desc.isNotEmpty) ...[
                      pw.SizedBox(height: 2),
                      pw.Text(desc, style: pw.TextStyle(font: fontRegular, fontSize: 9, color: PdfColors.grey800)),
                    ],
                  ],
                ),
              );
            }),
            pw.SizedBox(height: 8),
          ],

          // Education Section
          if (show('education') && educationList.isNotEmpty) ...[
            _buildSectionHeader('EDUCATION', fontBold, accentColor),
            ...educationList.map((edu) {
              final degree = edu['degree'] as String? ?? '';
              final institution = edu['institution'] as String? ?? '';
              final startDate = edu['start_date'] as String? ?? '';
              final endDate = edu['end_date'] as String? ?? '';
              final isCurrent = edu['is_current'] as bool? ?? false;
              final gpa = edu['gpa'] as String? ?? '';

              final dateStr = DateFormatter.formatDateRange(
                startDateIso: startDate,
                endDateIso: endDate,
                isCurrent: isCurrent,
              );

              return pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 6),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('$degree, $institution', style: pw.TextStyle(font: fontBold, fontSize: 10)),
                        if (gpa.isNotEmpty)
                          pw.Text('GPA: $gpa', style: pw.TextStyle(font: fontRegular, fontSize: 9, color: PdfColors.grey700)),
                      ],
                    ),
                    pw.Text(dateStr, style: pw.TextStyle(font: fontRegular, fontSize: 9, color: PdfColors.grey700)),
                  ],
                ),
              );
            }),
            pw.SizedBox(height: 8),
          ],

          // Skills Section
          if (show('skills') && skillsList.isNotEmpty) ...[
            _buildSectionHeader('SKILLS & COMPETENCIES', fontBold, accentColor),
            pw.Text(
              skillsList.map((s) => s['name'] as String? ?? '').where((n) => n.isNotEmpty).join(' • '),
              style: pw.TextStyle(font: fontRegular, fontSize: 9.5),
            ),
            pw.SizedBox(height: 10),
          ],

          // Certifications
          if (show('certifications') && certificationsList.isNotEmpty) ...[
            _buildSectionHeader('CERTIFICATIONS', fontBold, accentColor),
            ...certificationsList.map((c) {
              final name = c['name'] as String? ?? '';
              final org = c['issuing_organization'] as String? ?? '';
              final date = DateFormatter.formatMonthYear(c['issue_date'] as String?);
              return pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 4),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('$name — $org', style: pw.TextStyle(font: fontBold, fontSize: 9.5)),
                    pw.Text(date, style: pw.TextStyle(font: fontRegular, fontSize: 9)),
                  ],
                ),
              );
            }),
            pw.SizedBox(height: 8),
          ],

          // Achievements & Awards
          if (show('achievements') && achievementsList.isNotEmpty) ...[
            _buildSectionHeader('ACHIEVEMENTS & AWARDS', fontBold, accentColor),
            ...achievementsList.map((item) {
              final title = item['title'] as String? ?? '';
              final date = DateFormatter.formatMonthYear(item['date'] as String?);
              final desc = item['description'] as String? ?? '';
              return pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 6),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Expanded(
                          child: pw.Text(title, style: pw.TextStyle(font: fontBold, fontSize: 9.5)),
                        ),
                        if (date.isNotEmpty)
                          pw.Text(date, style: pw.TextStyle(font: fontRegular, fontSize: 9, color: PdfColors.grey700)),
                      ],
                    ),
                    if (desc.isNotEmpty) ...[
                      pw.SizedBox(height: 2),
                      pw.Text(desc, style: pw.TextStyle(font: fontRegular, fontSize: 9, color: PdfColors.grey800)),
                    ],
                  ],
                ),
              );
            }),
            pw.SizedBox(height: 8),
          ],

          // Extras Section (Languages & Hobbies)
          if (show('extras') && (languagesList.isNotEmpty || hobbiesList.isNotEmpty)) ...[
            _buildSectionHeader('LANGUAGES & INTERESTS', fontBold, accentColor),
            if (languagesList.isNotEmpty)
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 3),
                child: pw.Text(
                  'Languages: ${languagesList.map((l) => "${l['name'] as String? ?? ''}${l['proficiency'] != null && (l['proficiency'] as String).isNotEmpty ? " (${l['proficiency']})" : ""}").where((s) => s.isNotEmpty).join(', ')}',
                  style: pw.TextStyle(font: fontRegular, fontSize: 9.5),
                ),
              ),
            if (hobbiesList.isNotEmpty)
              pw.Text(
                'Interests: ${hobbiesList.map((h) => h.toString()).where((h) => h.isNotEmpty).join(', ')}',
                style: pw.TextStyle(font: fontRegular, fontSize: 9.5),
              ),
            pw.SizedBox(height: 8),
          ],
        ];
      },
    ),
  );
}

pw.Widget _buildSectionHeader(String title, pw.Font fontBold, PdfColor color) {
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(
        title,
        style: pw.TextStyle(font: fontBold, fontSize: 11, color: color),
      ),
      pw.SizedBox(height: 2),
      pw.Container(height: 1, color: PdfColors.grey400),
      pw.SizedBox(height: 6),
    ],
  );
}
