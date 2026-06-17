import 'package:dallel_builder/src/features/pdf_rendering/presentation/theme/pdf_theme.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class PdfChapterDividerWidget {
  const PdfChapterDividerWidget(this.theme);
  final DallelPdfTheme theme;

  pw.Widget build(String title, String subtitle, {PdfColor? backgroundColor}) {
    return pw.Directionality(
      textDirection: pw.TextDirection.rtl,
      child: pw.Stack(
        children: [
          pw.Positioned.fill(child: pw.Container(color: theme.colors.pageBackground)),
          pw.Center(
            child: pw.Container(
              width: double.infinity,
              margin: const pw.EdgeInsets.symmetric(horizontal: 18),
              padding: const pw.EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              decoration: pw.BoxDecoration(
                color: backgroundColor ?? theme.colors.h1Background1,
                borderRadius: pw.BorderRadius.circular(24),
              ),
              child: pw.Column(
                mainAxisSize: pw.MainAxisSize.min,
                children: [
                  pw.Text(title, textAlign: pw.TextAlign.center, style: theme.h1, maxLines: 4, softWrap: true),
                  if (subtitle.trim().isNotEmpty) ...[
                    pw.SizedBox(height: 18),
                    pw.Text(subtitle, textAlign: pw.TextAlign.center, style: pw.TextStyle(font: theme.fonts.bold, fontSize: 20, color: theme.colors.green, height: 1.35)),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
