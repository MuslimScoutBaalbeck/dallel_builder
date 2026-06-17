import 'package:dallel_builder/src/features/book_content/domain/entities/book_block.dart';
import 'package:dallel_builder/src/features/pdf_rendering/presentation/theme/pdf_theme.dart';
import 'package:dallel_builder/src/features/pdf_rendering/presentation/widgets/pdf_callout_widget.dart';
import 'package:dallel_builder/src/features/pdf_rendering/presentation/widgets/pdf_heading_widgets.dart';
import 'package:dallel_builder/src/features/pdf_rendering/presentation/widgets/pdf_list_widget.dart';
import 'package:dallel_builder/src/features/pdf_rendering/presentation/widgets/pdf_paragraph_widget.dart';
import 'package:dallel_builder/src/features/pdf_rendering/presentation/widgets/pdf_quote_widget.dart';
import 'package:pdf/widgets.dart' as pw;

class PdfWidgetFactory {
  PdfWidgetFactory(this.theme)
      : h1 = PdfHeading1(theme),
        h2 = PdfHeading2(theme),
        h3 = PdfHeading3(theme),
        paragraph = PdfParagraph(theme),
        quote = PdfQuote(theme),
        callout = PdfCallout(theme),
        list = PdfList(theme);

  final DallelPdfTheme theme;
  final PdfHeading1 h1;
  final PdfHeading2 h2;
  final PdfHeading3 h3;
  final PdfParagraph paragraph;
  final PdfQuote quote;
  final PdfCallout callout;
  final PdfList list;

  pw.Widget build(BookBlock block) {
    return switch (block) {
      HeadingBlock(level: 1) => h1.build(block),
      HeadingBlock(level: 2) => h2.build(block),
      HeadingBlock(level: 3) => h3.build(block),
      HeadingBlock() => h3.build(block),
      ParagraphBlock() => paragraph.build(block),
      QuoteBlock() => quote.build(block),
      CalloutBlock() => callout.build(block),
      ListBlock() => list.build(block),
      ImageBlock() => pw.SizedBox(),
      PageBreakBlock() => pw.NewPage(),
    };
  }
}
