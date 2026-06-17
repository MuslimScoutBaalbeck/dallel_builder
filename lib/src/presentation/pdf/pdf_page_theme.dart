import 'package:dallel_builder/src/presentation/pdf/pdf_theme.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class DallelPdfPageTheme {
  const DallelPdfPageTheme(this.theme);

  final DallelPdfTheme theme;

  pw.PageTheme build({
    pw.EdgeInsets margin = const pw.EdgeInsets.fromLTRB(42, 58, 42, 58),
  }) {
    return pw.PageTheme(
      pageFormat: PdfPageFormat.a4,
      margin: margin,
      textDirection: pw.TextDirection.rtl,
      theme: pw.ThemeData.withFont(
        base: theme.fonts.medium,
        bold: theme.fonts.bold,
      ),
      buildBackground: (_) => pw.FullPage(
        ignoreMargins: true,
        child: pw.Container(color: theme.colors.pageBackground),
      ),
    );
  }
}
