import 'package:dallel_builder/src/presentation/pdf/pdf_theme.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class PdfFooterWidget {
  const PdfFooterWidget(this.theme);
  final DallelPdfTheme theme;

  pw.Widget build(pw.Context context) {
    return pw.Directionality(
      textDirection: pw.TextDirection.rtl,
      child: pw.Container(
        alignment: pw.Alignment.centerRight,
        padding: const pw.EdgeInsets.only(top: 8),
        decoration: pw.BoxDecoration(
          border: pw.Border(top: pw.BorderSide(color: PdfColor.fromHex('#d8d0c2'), width: .5)),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.end,
          children: [
            pw.Text('${context.pageNumber}', style: theme.pageNumber),
            pw.SizedBox(width: 4),
            pw.Text('صفحة', style: theme.pageWord),
          ],
        ),
      ),
    );
  }
}
