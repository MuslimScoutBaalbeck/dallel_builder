import 'package:dallel_builder/src/features/book_content/domain/entities/book_block.dart';
import 'package:dallel_builder/src/features/pdf_rendering/presentation/theme/pdf_theme.dart';
import 'package:dallel_builder/src/features/pdf_rendering/presentation/widgets/pdf_block_widget.dart';
import 'package:pdf/widgets.dart' as pw;

class PdfHeading1 implements PdfBlockWidget<HeadingBlock> {
  const PdfHeading1(this.theme);
  final DallelPdfTheme theme;

  @override
  pw.Widget build(HeadingBlock block) => pw.NewPage();
}

class PdfHeading2 implements PdfBlockWidget<HeadingBlock> {
  const PdfHeading2(this.theme);
  final DallelPdfTheme theme;

  @override
  pw.Widget build(HeadingBlock block) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 18, bottom: 14),
      padding: const pw.EdgeInsets.only(bottom: 6),
      decoration: pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: theme.colors.green, width: 1.2)),
      ),
      child: pw.Text(block.text, textAlign: pw.TextAlign.right, style: theme.h2),
    );
  }
}

class PdfHeading3 implements PdfBlockWidget<HeadingBlock> {
  const PdfHeading3(this.theme);
  final DallelPdfTheme theme;

  @override
  pw.Widget build(HeadingBlock block) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(top: 12, bottom: 7),
      child: pw.Text(block.text, textAlign: pw.TextAlign.right, style: theme.h3),
    );
  }
}
