import 'package:dallel_builder/src/features/book_content/domain/entities/book_block.dart';
import 'package:dallel_builder/src/features/pdf_rendering/presentation/theme/pdf_theme.dart';
import 'package:dallel_builder/src/features/pdf_rendering/presentation/widgets/pdf_block_widget.dart';
import 'package:pdf/widgets.dart' as pw;

class PdfParagraph implements PdfBlockWidget<ParagraphBlock> {
  const PdfParagraph(this.theme);
  final DallelPdfTheme theme;

  @override
  pw.Widget build(ParagraphBlock block) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 9),
        child: pw.Text(block.text, textAlign: pw.TextAlign.justify, style: theme.body),
      );
}
