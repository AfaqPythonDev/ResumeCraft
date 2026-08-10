import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/secondary_button.dart';
import '../../data/models/resume_doc.dart';
import '../../data/repositories/resume_repository.dart';
import 'pdf_templates/pdf_builder.dart';

class PdfExportScreen extends StatefulWidget {
  final String format;
  final String template;
  final String accentColorHex;
  final Map<String, dynamic>? snapshot;

  const PdfExportScreen({
    super.key,
    required this.format,
    required this.template,
    required this.accentColorHex,
    this.snapshot,
  });

  @override
  State<PdfExportScreen> createState() => _PdfExportScreenState();
}

class _PdfExportScreenState extends State<PdfExportScreen> {
  Uint8List? _pdfBytes;
  bool _isGenerating = true;
  String? _pdfFileName;

  @override
  void initState() {
    super.initState();
    _generateAndSave();
  }

  Future<void> _generateAndSave() async {
    try {
      final snap = widget.snapshot ?? {};
      final profile = snap['profile'] as Map<String, dynamic>? ?? {};
      final name = profile['full_name'] as String? ?? 'Resume';
      final cleanName = name.replaceAll(RegExp(r'[^\w]'), '_');
      _pdfFileName = '${cleanName}_Resume_${widget.template}.pdf';

      final bytes = await PdfBuilder.buildPdf(
        snapshot: snap,
        format: widget.format,
        template: widget.template,
        accentColorHex: widget.accentColorHex,
      );

      // Save to My Resumes Repository
      final doc = ResumeDoc(
        title: '$name CV (${widget.template})',
        format: widget.format,
        template: widget.template,
        accentColorHex: widget.accentColorHex,
        snapshot: snap,
      );
      if (mounted) {
        await context.read<ResumeRepository>().saveResume(doc);
      }

      setState(() {
        _pdfBytes = bytes;
        _isGenerating = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  Future<void> _downloadPdf() async {
    if (_pdfBytes == null || _pdfFileName == null) return;

    try {
      final tempDir = await getTemporaryDirectory();
      final tempFile = File('${tempDir.path}/$_pdfFileName');
      await tempFile.writeAsBytes(_pdfBytes!);

      if (!kIsWeb && Platform.isAndroid) {
        final params = SaveFileDialogParams(sourceFilePath: tempFile.path);
        final filePath = await FlutterFileDialog.saveFile(params: params);
        if (filePath != null && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Saved to Downloads successfully! 🎉'), backgroundColor: AppColors.success),
          );
        }
      } else {
        await Printing.sharePdf(bytes: _pdfBytes!, filename: _pdfFileName!);
      }
    } catch (_) {
      if (mounted && _pdfBytes != null) {
        await Printing.sharePdf(bytes: _pdfBytes!, filename: _pdfFileName!);
      }
    }
  }

  Future<void> _sharePdf() async {
    if (_pdfBytes == null || _pdfFileName == null) return;
    try {
      final tempDir = await getTemporaryDirectory();
      final tempFile = File('${tempDir.path}/$_pdfFileName');
      await tempFile.writeAsBytes(_pdfBytes!);
      await Share.shareXFiles([XFile(tempFile.path)], text: 'Check out my resume!');
    } catch (_) {
      await Printing.sharePdf(bytes: _pdfBytes!, filename: _pdfFileName!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text('Export PDF', style: AppTypography.titleLarge(isDark: isDark)),
        actions: [
          IconButton(
            icon: const Icon(Icons.home_outlined),
            onPressed: () => context.go('/home'),
          ),
        ],
      ),
      body: SafeArea(
        child: _isGenerating
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(AppColors.secondaryGold)),
                    const SizedBox(height: 16),
                    Text('Crafting your PDF resume…', style: AppTypography.headlineMedium(isDark: isDark)),
                  ],
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    Container(
                      width: 90,
                      height: 90,
                      decoration: const BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check, size: 56, color: Colors.white),
                    ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
                    const SizedBox(height: 24),
                    Text('Your Resume is Ready! 🎉', style: AppTypography.headlineLarge(isDark: isDark), textAlign: TextAlign.center),
                    const SizedBox(height: 8),
                    Text(
                      'Your resume has been converted into a high-resolution PDF document.',
                      style: AppTypography.bodyMedium(isDark: isDark),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 36),

                    PrimaryButton(
                      label: '📥 Download PDF to Device',
                      onPressed: _downloadPdf,
                    ),
                    const SizedBox(height: 14),
                    SecondaryButton(
                      label: '📤 Share PDF (WhatsApp / Email)',
                      onPressed: _sharePdf,
                      icon: Icons.share,
                    ),
                    const SizedBox(height: 14),
                    SecondaryButton(
                      label: '🖨️ Print / Open System Viewer',
                      onPressed: () {
                        if (_pdfBytes != null) {
                          Printing.layoutPdf(onLayout: (format) async => _pdfBytes!);
                        }
                      },
                      icon: Icons.print_outlined,
                    ),
                    const SizedBox(height: 32),

                    TextButton(
                      onPressed: () => context.go('/home'),
                      child: Text('Return to Home Dashboard', style: AppTypography.buttonText(color: AppColors.secondaryGold)),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
