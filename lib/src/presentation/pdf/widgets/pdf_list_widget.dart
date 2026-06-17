import 'package:dallel_builder/src/domain/entities/book_block.dart';
import 'package:dallel_builder/src/presentation/pdf/pdf_theme.dart';
import 'package:dallel_builder/src/presentation/pdf/widgets/pdf_block_widget.dart';
import 'package:pdf/widgets.dart' as pw;

class PdfList implements PdfBlockWidget<ListBlock> {
  const PdfList(this.theme);
  final DallelPdfTheme theme;

  @override
  pw.Widget build(ListBlock block) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 10),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < block.items.length; i++)
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 5),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Expanded(child: pw.Text(block.items[i], textAlign: pw.TextAlign.right, style: theme.body)),
                  pw.SizedBox(width: 8),
                  pw.Text(block.ordered ? '${i + 1}.' : '•', style: theme.bodyBold),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
