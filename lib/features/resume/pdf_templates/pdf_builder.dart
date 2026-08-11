import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'ats_template.dart';
import 'modern_template.dart';
import 'professional_template.dart';
import 'creative_template.dart';
import 'executive_template.dart';

class PdfBuilder {
  static Future<Uint8List> buildPdf({
    required Map<String, dynamic> snapshot,
    required String format,
    required String template,
    required String accentColorHex,
    Map<String, bool>? visibleSections,
  }) async {
    // Load bundled TTF fonts safely via rootBundle
    final interRegularBytes = await rootBundle.load('assets/fonts/Inter-Regular.ttf');
    final interBoldBytes = await rootBundle.load('assets/fonts/Inter-Bold.ttf');
    final loraRegularBytes = await rootBundle.load('assets/fonts/Lora-Regular.ttf');
    final loraBoldBytes = await rootBundle.load('assets/fonts/Lora-Bold.ttf');

    final fontInter = pw.Font.ttf(interRegularBytes);
    final fontInterBold = pw.Font.ttf(interBoldBytes);
    final fontLora = pw.Font.ttf(loraRegularBytes);
    final fontLoraBold = pw.Font.ttf(loraBoldBytes);

    // Parse hex color string to PdfColor
    PdfColor accentColor = PdfColor.fromHex(accentColorHex.replaceAll('#', ''));

    final doc = pw.Document();

    switch (template) {
      case 'Modern':
        await buildModernTemplate(doc, snapshot, format, accentColor, fontInter, fontInterBold, visibleSections);
        break;
      case 'Professional':
      case 'Corporate':
        await buildProfessionalTemplate(doc, snapshot, format, accentColor, fontLora, fontLoraBold, fontInter, visibleSections);
        break;
      case 'Creative':
      case 'Infographic':
        await buildCreativeTemplate(doc, snapshot, format, accentColor, fontInter, fontInterBold, visibleSections);
        break;
      case 'Executive':
        await buildExecutiveTemplate(doc, snapshot, format, accentColor, fontLora, fontLoraBold, fontInter, visibleSections);
        break;
      case 'ATS-Friendly':
      default:
        await buildAtsTemplate(doc, snapshot, format, accentColor, fontInter, fontInterBold, visibleSections);
        break;
    }

    return doc.save();
  }
}
