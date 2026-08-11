import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../../core/utils/date_formatter.dart';

Future<void> buildCreativeTemplate(
  pw.Document doc,
  Map<String, dynamic> snapshot,
  String format,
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
        pw.Text('ABOUT ME', style: pw.TextStyle(font: fontBold, fontSize: 11, color: accentColor)),
        pw.SizedBox(height: 4),
        pw.Text(profile['summary'] as String, style: pw.TextStyle(font: fontRegular, fontSize: 9.5)),
        pw.SizedBox(height: 14),
      ],
    );
  }

  pw.Widget? buildExperience() {
    if (!show('experience') || experiences.isEmpty) return null;
    final title = format == 'Functional' ? 'CAREER HISTORY' : 'CAREER TIMELINE';
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(title, style: pw.TextStyle(font: fontBold, fontSize: 11, color: accentColor)),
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
    );
  }

  pw.Widget? buildProjects() {
    if (!show('projects') || projectsList.isEmpty) return null;
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('FEATURED PROJECTS', style: pw.TextStyle(font: fontBold, fontSize: 11, color: accentColor)),
        pw.SizedBox(height: 6),
        ...projectsList.map((p) {
          final name = p['name'] as String? ?? '';
          final desc = p['description'] as String? ?? '';
          return pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 6),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(name, style: pw.TextStyle(font: fontBold, fontSize: 9.5)),
                if (desc.isNotEmpty)
                  pw.Text(desc, style: pw.TextStyle(font: fontRegular, fontSize: 9)),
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
        pw.Text('EDUCATION', style: pw.TextStyle(font: fontBold, fontSize: 11, color: accentColor)),
        pw.SizedBox(height: 6),
        ...educationList.map((edu) {
          return pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 6),
            child: pw.Text('${edu['degree']} — ${edu['institution']}', style: pw.TextStyle(font: fontBold, fontSize: 9.5)),
          );
        }),
        pw.SizedBox(height: 12),
      ],
    );
  }

  pw.Widget? buildSkills() {
    if (!show('skills') || skillsList.isEmpty) return null;
    final title = (format == 'Functional' || format == 'Combination') ? 'CORE COMPETENCIES' : 'KEY SKILLS & STRENGTHS';
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(title, style: pw.TextStyle(font: fontBold, fontSize: 11, color: accentColor)),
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
        pw.SizedBox(height: 12),
      ],
    );
  }

  pw.Widget? buildAchievements() {
    if (!show('achievements') || achievementsList.isEmpty) return null;
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('HONORS & ACHIEVEMENTS', style: pw.TextStyle(font: fontBold, fontSize: 11, color: accentColor)),
        pw.SizedBox(height: 6),
        ...achievementsList.map((item) {
          final title = item['title'] as String? ?? '';
          final date = DateFormatter.formatMonthYear(item['date'] as String?);
          final desc = item['description'] as String? ?? '';
          return pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 8),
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
                    pw.Expanded(
                      child: pw.Text(title, style: pw.TextStyle(font: fontBold, fontSize: 9.5)),
                    ),
                    if (date.isNotEmpty)
                      pw.Text(date, style: pw.TextStyle(font: fontRegular, fontSize: 8.5, color: accentColor)),
                  ],
                ),
                if (desc.isNotEmpty) ...[
                  pw.SizedBox(height: 2),
                  pw.Text(desc, style: pw.TextStyle(font: fontRegular, fontSize: 9)),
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
        pw.Text('CERTIFICATIONS', style: pw.TextStyle(font: fontBold, fontSize: 11, color: accentColor)),
        pw.SizedBox(height: 6),
        ...certificationsList.map((c) {
          final name = c['name'] as String? ?? '';
          final org = c['issuing_organization'] as String? ?? '';
          return pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 4),
            child: pw.Text('$name — $org', style: pw.TextStyle(font: fontBold, fontSize: 9)),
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
        pw.Text('LANGUAGES & INTERESTS', style: pw.TextStyle(font: fontBold, fontSize: 11, color: accentColor)),
        pw.SizedBox(height: 6),
        if (languagesList.isNotEmpty)
          pw.Text('Languages: ${languagesList.map((l) => l['name'] as String? ?? '').where((n) => n.isNotEmpty).join(', ')}', style: pw.TextStyle(font: fontRegular, fontSize: 9)),
        if (hobbiesList.isNotEmpty)
          pw.Text('Hobbies: ${hobbiesList.map((h) => h.toString()).where((h) => h.isNotEmpty).join(', ')}', style: pw.TextStyle(font: fontRegular, fontSize: 9)),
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
      margin: const pw.EdgeInsets.all(28),
      build: (pw.Context context) {
        final contentWidgets = <pw.Widget>[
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
