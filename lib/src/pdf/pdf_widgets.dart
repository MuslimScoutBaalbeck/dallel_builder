import 'package:dallel_builder/src/models/book_models.dart';
import 'package:dallel_builder/src/pdf/pdf_theme.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class DallelPdfWidgets {
  const DallelPdfWidgets(this.theme);

  final DallelPdfTheme theme;

  pw.Widget rtl(pw.Widget child) {
    return pw.Directionality(
      textDirection: pw.TextDirection.rtl,
      child: child,
    );
  }

  pw.Widget pageBackground() {
    return pw.FullPage(
      ignoreMargins: true,
      child: pw.Container(color: theme.pageBackground),
    );
  }

  /// Heading 1 page:
  /// Center of page, huge text, custom background behind the text.
  pw.Widget chapterDivider(
      String title,
      String subtitle, {
        PdfColor? backgroundColor,
      }) {
    return rtl(
      pw.Stack(
        children: [
          pw.Positioned.fill(
            child: pw.Container(color: theme.pageBackground),
          ),
          pw.Center(
            child: pw.Container(
              width: double.infinity,
              margin: const pw.EdgeInsets.symmetric(horizontal: 18),
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 32,
              ),
              decoration: pw.BoxDecoration(
                color: backgroundColor ?? theme.softGreen,
                borderRadius: pw.BorderRadius.circular(24),
              ),
              child: pw.Column(
                mainAxisSize: pw.MainAxisSize.min,
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  pw.Text(
                    title,
                    textAlign: pw.TextAlign.center,
                    style: theme.h1,
                    maxLines: 4,
                    softWrap: true,
                  ),
                  if (subtitle.trim().isNotEmpty) ...[
                    pw.SizedBox(height: 18),
                    pw.Text(
                      subtitle,
                      textAlign: pw.TextAlign.center,
                      style: pw.TextStyle(
                        font: theme.bold,
                        fontSize: 20,
                        color: theme.green,
                        height: 1.35,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget block(BookBlock block, {required int index}) {
    return switch (block) {
      final HeadingBlock b => heading(b),
      final ParagraphBlock b => paragraph(b.text),
      final QuoteBlock b => quote(b.text),
      final ListBlock b => list(b),
      final CalloutBlock b => callout(b),
      final ImageBlock _ => pw.SizedBox(),
      PageBreakBlock _ => pw.NewPage(),
    };
  }

  pw.Widget heading(HeadingBlock block) {
    if (block.level == 1) {
      // In content pages, H1 should usually start a new page.
      // Most H1s are skipped in renderer because chapterDivider handles them.
      return pw.NewPage();
    }

    if (block.level == 2) {
      return pw.Container(
        margin: const pw.EdgeInsets.only(top: 18, bottom: 14),
        padding: const pw.EdgeInsets.only(bottom: 6),
        decoration: pw.BoxDecoration(
          border: pw.Border(
            bottom: pw.BorderSide(color: theme.green, width: 1.2),
          ),
        ),
        child: pw.Text(
          block.text,
          textAlign: pw.TextAlign.right,
          style: theme.h2,
        ),
      );
    }

    return pw.Padding(
      padding: const pw.EdgeInsets.only(top: 12, bottom: 7),
      child: pw.Text(
        block.text,
        textAlign: pw.TextAlign.right,
        style: theme.h3,
      ),
    );
  }

  pw.Widget paragraph(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 9),
      child: pw.Text(
        text,
        textAlign: pw.TextAlign.justify,
        style: theme.body,
      ),
    );
  }

  pw.Widget quote(String text) {
    return pw.Container(
      margin: const pw.EdgeInsets.symmetric(vertical: 10),
      padding: const pw.EdgeInsets.all(14),
      decoration: pw.BoxDecoration(
        color: PdfColor.fromHex('#ede6d8'),
        borderRadius: pw.BorderRadius.circular(10),
        border: pw.Border(
          right: pw.BorderSide(color: theme.green, width: 5),
        ),
      ),
      child: pw.Text(
        text,
        textAlign: pw.TextAlign.right,
        style: theme.bodyBold,
      ),
    );
  }

  pw.Widget callout(CalloutBlock block) {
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
        color: PdfColor.fromHex('#ede6d8'),
        borderRadius: pw.BorderRadius.circular(12),
        border: pw.Border.all(color: theme.green, width: .8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Text(
            title,
            textAlign: pw.TextAlign.right,
            style: pw.TextStyle(
              font: theme.bold,
              fontSize: 15,
              color: theme.green,
            ),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            block.text,
            textAlign: pw.TextAlign.right,
            style: theme.body,
          ),
        ],
      ),
    );
  }

  pw.Widget list(ListBlock block) {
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
                  pw.Expanded(
                    child: pw.Text(
                      block.items[i],
                      textAlign: pw.TextAlign.right,
                      style: theme.body,
                    ),
                  ),
                  pw.SizedBox(width: 8),
                  pw.Text(
                    block.ordered ? '${i + 1}.' : '•',
                    style: theme.bodyBold,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}