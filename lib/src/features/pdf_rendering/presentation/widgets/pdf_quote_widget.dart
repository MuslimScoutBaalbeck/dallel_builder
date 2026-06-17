import 'package:dallel_builder/src/features/book_content/domain/entities/book_block.dart';
import 'package:dallel_builder/src/features/pdf_rendering/presentation/theme/pdf_theme.dart';
import 'package:dallel_builder/src/features/pdf_rendering/presentation/widgets/pdf_block_widget.dart';
import 'package:pdf/widgets.dart' as pw;

class PdfQuote implements PdfBlockWidget<QuoteBlock> {
  const PdfQuote(this.theme);
  final DallelPdfTheme theme;

  @override
  pw.Widget build(QuoteBlock block) => pw.Container(
        margin: const pw.EdgeInsets.symmetric(vertical: 10),
        padding: const pw.EdgeInsets.all(14),
        decoration: pw.BoxDecoration(
          color: theme.colors.calloutBackground,
          borderRadius: pw.BorderRadius.circular(10),
          border: pw.Border(right: pw.BorderSide(color: theme.colors.green, width: 5)),
        ),
        child: pw.Text(block.text, textAlign: pw.TextAlign.right, style: theme.bodyBold),
      );
}
