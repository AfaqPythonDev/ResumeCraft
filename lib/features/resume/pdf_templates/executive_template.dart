import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../../core/utils/date_formatter.dart';

Future<void> buildExecutiveTemplate(
  pw.Document doc,
  Map<String, dynamic> snapshot,
  String format,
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
  final achievementsList = (snapshot['achievements'] as List<dynamic>?) ?? [];
  final projectsList = (snapshot['projects'] as List<dynamic>?) ?? [];
  final languagesList = (snapshot['languages'] as List<dynamic>?) ?? [];
  final hobbiesList = (snapshot['hobbies'] as List<dynamic>?) ?? [];

  bool show(String sectionKey) => visibleSections?[sectionKey] ?? true;

  List<String> sectionOrder;
  switch (format) {
    case 'Functional':
      sectionOrder = ['summary', 'skills', 'projects', 'education', 'certifications', 'achievements', 'experience', 'extras'];
      break;
    case 'Combination':
      sectionOrder = ['summary', 'skills', 'experience', 'projects', 'education', 'certifications', 'achievements', 'extras'];
      break;
    case 'Targeted':
      sectionOrder = ['summary', 'experience', 'projects', 'skills', 'education', 'certifications', 'achievements', 'extras'];
      break;
    case 'Reverse-Chronological':
    default:
      sectionOrder = ['summary', 'experience', 'projects', 'education', 'skills', 'certifications', 'achievements', 'extras'];
      break;
  }

  pw.Widget? buildSummary() {
    if (!show('summary') || (profile['summary'] as String? ?? '').isEmpty) return null;
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('EXECUTIVE SUMMARY', style: pw.TextStyle(font: fontSerifBold, fontSize: 12, color: accentColor, letterSpacing: 1)),
        pw.SizedBox(height: 6),
        pw.Text(profile['summary'] as String, style: pw.TextStyle(font: fontSerif, fontSize: 10, lineSpacing: 3)),
        pw.SizedBox(height: 14),
      ],
    );
  }

  pw.Widget? buildExperience() {
    if (!show('experience') || experiences.isEmpty) return null;
    final title = format == 'Functional' ? 'EXECUTIVE APPOINTMENTS' : 'LEADERSHIP & EXPERIENCE';
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(title, style: pw.TextStyle(font: fontSerifBold, fontSize: 12, color: accentColor, letterSpacing: 1)),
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
        pw.SizedBox(height: 12),
      ],
    );
  }

  pw.Widget? buildProjects() {
    if (!show('projects') || projectsList.isEmpty) return null;
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('KEY PROJECTS', style: pw.TextStyle(font: fontSerifBold, fontSize: 12, color: accentColor, letterSpacing: 1)),
        pw.SizedBox(height: 8),
        ...projectsList.map((p) {
          final name = p['name'] as String? ?? '';
          final desc = p['description'] as String? ?? '';
          return pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 6),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(name, style: pw.TextStyle(font: fontSerifBold, fontSize: 10)),
                if (desc.isNotEmpty)
                  pw.Text(desc, style: pw.TextStyle(font: fontSerif, fontSize: 9.5)),
              ],
            ),
          );
        }),
        pw.SizedBox(height: 12),
      ],
    );
  }

  pw.Widget? buildEducation() {
    if (!show('education') || educationList.isEmpty) return null;
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('EDUCATION & CREDENTIALS', style: pw.TextStyle(font: fontSerifBold, fontSize: 12, color: accentColor, letterSpacing: 1)),
        pw.SizedBox(height: 8),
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
        pw.SizedBox(height: 12),
      ],
    );
  }

  pw.Widget? buildSkills() {
    if (!show('skills') || skillsList.isEmpty) return null;
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('CORE COMPETENCIES', style: pw.TextStyle(font: fontSerifBold, fontSize: 12, color: accentColor, letterSpacing: 1)),
        pw.SizedBox(height: 6),
        pw.Text(skillsList.map((s) => s['name'] as String? ?? '').where((n) => n.isNotEmpty).join(' • '), style: pw.TextStyle(font: fontSerif, fontSize: 10)),
        pw.SizedBox(height: 12),
      ],
    );
  }

  pw.Widget? buildAchievements() {
    if (!show('achievements') || achievementsList.isEmpty) return null;
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('KEY ACHIEVEMENTS & HONORS', style: pw.TextStyle(font: fontSerifBold, fontSize: 12, color: accentColor, letterSpacing: 1)),
        pw.SizedBox(height: 8),
        ...achievementsList.map((item) {
          final title = item['title'] as String? ?? '';
          final date = DateFormatter.formatMonthYear(item['date'] as String?);
          final desc = item['description'] as String? ?? '';
          return pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 8),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Expanded(
                      child: pw.Text(title, style: pw.TextStyle(font: fontSerifBold, fontSize: 10)),
                    ),
                    if (date.isNotEmpty)
                      pw.Text(date, style: pw.TextStyle(font: fontSans, fontSize: 9, color: PdfColors.grey700)),
                  ],
                ),
                if (desc.isNotEmpty) ...[
                  pw.SizedBox(height: 2),
                  pw.Text(desc, style: pw.TextStyle(font: fontSerif, fontSize: 9.5)),
                ],
              ],
            ),
          );
        }),
        pw.SizedBox(height: 12),
      ],
    );
  }

  pw.Widget? buildCertifications() {
    if (!show('certifications') || certificationsList.isEmpty) return null;
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('CERTIFICATIONS', style: pw.TextStyle(font: fontSerifBold, fontSize: 12, color: accentColor, letterSpacing: 1)),
        pw.SizedBox(height: 8),
        ...certificationsList.map((c) {
          final name = c['name'] as String? ?? '';
          final org = c['issuing_organization'] as String? ?? '';
          return pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 4),
            child: pw.Text('$name — $org', style: pw.TextStyle(font: fontSerif, fontSize: 9.5)),
          );
        }),
        pw.SizedBox(height: 12),
      ],
    );
  }

  pw.Widget? buildExtras() {
    if (!show('extras') || (languagesList.isEmpty && hobbiesList.isEmpty)) return null;
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('LANGUAGES & INTERESTS', style: pw.TextStyle(font: fontSerifBold, fontSize: 12, color: accentColor, letterSpacing: 1)),
        pw.SizedBox(height: 6),
        if (languagesList.isNotEmpty)
          pw.Text('Languages: ${languagesList.map((l) => l['name'] as String? ?? '').where((n) => n.isNotEmpty).join(', ')}', style: pw.TextStyle(font: fontSerif, fontSize: 9.5)),
        if (hobbiesList.isNotEmpty)
          pw.Text('Interests: ${hobbiesList.map((h) => h.toString()).where((h) => h.isNotEmpty).join(', ')}', style: pw.TextStyle(font: fontSerif, fontSize: 9.5)),
      ],
    );
  }

  final Map<String, pw.Widget? Function()> builders = {
    'summary': buildSummary,
    'experience': buildExperience,
    'projects': buildProjects,
    'education': buildEducation,
    'skills': buildSkills,
    'achievements': buildAchievements,
    'certifications': buildCertifications,
    'extras': buildExtras,
  };

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(40),
      build: (pw.Context context) {
        final contentWidgets = <pw.Widget>[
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
                  pw.Text(profile['email'] as String? ?? '', style: pw.TextStyle(font: fontSans, fontSize: 9, color: PdfColors.grey700)),
                  pw.Text(profile['phone'] as String? ?? '', style: pw.TextStyle(font: fontSans, fontSize: 9, color: PdfColors.grey700)),
                  pw.Text(profile['address'] as String? ?? '', style: pw.TextStyle(font: fontSans, fontSize: 9, color: PdfColors.grey700)),
                  pw.Text(profile['linkedin'] as String? ?? '', style: pw.TextStyle(font: fontSans, fontSize: 9, color: PdfColors.grey700)),
                ],
              ),
              pw.SizedBox(height: 6),
              pw.Container(height: 0.5, color: PdfColors.grey400),
            ],
          ),
          pw.SizedBox(height: 16),
        ];

        for (final key in sectionOrder) {
          final b = builders[key];
          if (b != null) {
            final w = b();
            if (w != null) contentWidgets.add(w);
          }
        }

        return contentWidgets;
      },
    ),
  );
}
