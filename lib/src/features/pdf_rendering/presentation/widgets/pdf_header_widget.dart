import 'package:dallel_builder/src/features/book_content/domain/entities/book_chapter.dart';
import 'package:dallel_builder/src/features/pdf_rendering/presentation/theme/pdf_theme.dart';
import 'package:pdf/widgets.dart' as pw;

class PdfHeaderWidget {
  const PdfHeaderWidget(this.theme);
  final DallelPdfTheme theme;

  pw.Widget build(pw.Context context, BookChapter chapter) {
    return pw.Directionality(
      textDirection: pw.TextDirection.rtl,
      child: pw.Container(
        padding: const pw.EdgeInsets.only(bottom: 8),
        decoration: pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: theme.colors.green, width: .6))),
        child: pw.Row(
          children: [
            pw.Expanded(child: pw.Text(chapter.title, textAlign: pw.TextAlign.right, style: theme.small)),
            pw.SizedBox(width: 10),
            pw.Text('دليل أمانة السر الكشفية', style: theme.small),
          ],
        ),
      ),
    );
  }
}
