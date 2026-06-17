import 'package:dallel_builder/src/features/book_content/domain/entities/book_block.dart';
import 'package:dallel_builder/src/features/pdf_rendering/presentation/theme/pdf_theme.dart';
import 'package:dallel_builder/src/features/pdf_rendering/presentation/widgets/pdf_block_widget.dart';
import 'package:pdf/widgets.dart' as pw;

class PdfCallout implements PdfBlockWidget<CalloutBlock> {
  const PdfCallout(this.theme);
  final DallelPdfTheme theme;

  @override
  pw.Widget build(CalloutBlock block) {
    final title = switch (block.kind) {
      'warning' => 'تنبيه',
      'rule' => 'قاعدة عملية',
      'important' => 'مهم',
      _ => 'ملاحظة',
    };
    return pw.Container(
      margin: const pw.EdgeInsets.symmetric(vertical: 10),
      padding: const pw.EdgeInsets.all(14),
      decoration: pw.BoxDecoration(
        color: theme.colors.calloutBackground,
        borderRadius: pw.BorderRadius.circular(12),
        border: pw.Border.all(color: theme.colors.green, width: .8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Text(title, textAlign: pw.TextAlign.right, style: pw.TextStyle(font: theme.fonts.bold, fontSize: 15, color: theme.colors.green)),
          pw.SizedBox(height: 6),
          pw.Text(block.text, textAlign: pw.TextAlign.right, style: theme.body),
        ],
      ),
    );
  }
}
