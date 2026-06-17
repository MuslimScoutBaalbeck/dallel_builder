import 'dart:io';

import 'package:dallel_builder/src/domain/entities/book_block.dart';
import 'package:dallel_builder/src/domain/entities/book_chapter.dart';
import 'package:dallel_builder/src/domain/entities/book_project.dart';
import 'package:dallel_builder/src/domain/entities/table_of_contents.dart';
import 'package:dallel_builder/src/infrastructure/pdf/pdf_toc_builder.dart';
import 'package:dallel_builder/src/presentation/pdf/pdf_page_theme.dart';
import 'package:dallel_builder/src/presentation/pdf/pdf_theme.dart';
import 'package:dallel_builder/src/presentation/pdf/widgets/pdf_chapter_divider_widget.dart';
import 'package:dallel_builder/src/presentation/pdf/widgets/pdf_footer_widget.dart';
import 'package:dallel_builder/src/presentation/pdf/widgets/pdf_header_widget.dart';
import 'package:dallel_builder/src/presentation/pdf/widgets/pdf_widget_factory.dart';
import 'package:path/path.dart' as p;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class PdfBookRenderer {
  PdfBookRenderer({required this.projectRoot, required this.theme})
      : pageTheme = DallelPdfPageTheme(theme),
        factory = PdfWidgetFactory(theme),
        footer = PdfFooterWidget(theme),
        header = PdfHeaderWidget(theme),
        divider = PdfChapterDividerWidget(theme);

  final String projectRoot;
  final DallelPdfTheme theme;
  final DallelPdfPageTheme pageTheme;
  final PdfWidgetFactory factory;
  final PdfFooterWidget footer;
  final PdfHeaderWidget header;
  final PdfChapterDividerWidget divider;

  Future<File> render(BookProject book, {required String outputPath}) async {
    final doc = pw.Document(
      title: book.title,
      author: book.author,
      subject: book.subtitle,
      creator: 'Dallel Builder',
    );

    await _addCover(doc, book);
    _addToc(doc, const PdfTocBuilder().build(book));

    final chapters = book.chapters.where((c) => !c.id.startsWith('00-cover')).toList();
    for (var i = 0; i < chapters.length; i++) {
      _addChapterDivider(doc, chapters[i], i);
      await _addChapterContent(doc, chapters[i]);
    }

    final file = File(p.join(projectRoot, outputPath));
    await file.parent.create(recursive: true);
    await file.writeAsBytes(await doc.save());
    return file;
  }

  Future<void> _addCover(pw.Document doc, BookProject book) async {
    final coverFile = File(p.join(projectRoot, book.coverImage));
    final cover = coverFile.existsSync() ? pw.MemoryImage(await coverFile.readAsBytes()) : null;
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (_) => pw.Directionality(
          textDirection: pw.TextDirection.rtl,
          child: pw.Stack(
            children: [
              pw.Positioned.fill(
                child: cover != null ? pw.Image(cover, fit: pw.BoxFit.cover) : pw.Container(color: theme.colors.pageBackground),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _addToc(pw.Document doc, List<TocItem> items) {
    doc.addPage(
      pw.MultiPage(
        pageTheme: pageTheme.build(margin: const pw.EdgeInsets.fromLTRB(44, 54, 44, 54)),
        maxPages: 50,
        footer: footer.build,
        build: (_) => [
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                pw.Container(
                  alignment: pw.Alignment.centerRight,
                  padding: const pw.EdgeInsets.only(bottom: 8),
                  decoration: pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: theme.colors.green, width: 1.5))),
                  child: pw.Text('المحتويات', textAlign: pw.TextAlign.right, style: theme.h2),
                ),
                pw.SizedBox(height: 22),
                for (final item in items) ...[
                  _tocLevel1(item),
                  for (final child in item.children) _tocLevel2(child),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _tocLevel1(TocItem item) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 8, top: 6),
      child: pw.Text(item.title, textAlign: pw.TextAlign.right, style: theme.bodyBold),
    );
  }

  pw.Widget _tocLevel2(TocItem item) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(right: 18, bottom: 6),
      child: pw.Text(item.title, textAlign: pw.TextAlign.right, style: theme.body),
    );
  }

  void _addChapterDivider(pw.Document doc, BookChapter chapter, int index) {
    final parts = chapter.title.split('—');
    final title = parts.first.trim();
    final subtitle = parts.length > 1 ? parts.sublist(1).join('—').trim() : (chapter.subtitle ?? '');
    final backgrounds = [theme.colors.h1Background1, theme.colors.h1Background2, theme.colors.h1Background3];

    doc.addPage(
      pw.Page(
        pageTheme: pageTheme.build(margin: pw.EdgeInsets.zero),
        build: (_) => divider.build(title, subtitle, backgroundColor: backgrounds[index % backgrounds.length]),
      ),
    );
  }

  Future<void> _addChapterContent(pw.Document doc, BookChapter chapter) async {
    final blocks = <pw.Widget>[];
    for (var i = 0; i < chapter.blocks.length; i++) {
      final block = chapter.blocks[i];
      if (i == 0 && block is HeadingBlock && block.level == 1) continue;

      if (block is ImageBlock) {
        final image = await _image(block);
        if (image != null) blocks.add(image);
      } else {
        blocks.add(factory.build(block));
      }
    }

    doc.addPage(
      pw.MultiPage(
        pageTheme: pageTheme.build(),
        maxPages: 1000,
        header: (context) => header.build(context, chapter),
        footer: footer.build,
        build: (_) => [
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: blocks),
          ),
        ],
      ),
    );
  }

  Future<pw.Widget?> _image(ImageBlock block) async {
    final candidates = [
      p.join(projectRoot, block.path),
      p.join(projectRoot, 'assets', 'images', p.basename(block.path)),
      p.join(projectRoot, block.path.replaceAll('../', '')),
    ];
    for (final candidate in candidates) {
      final file = File(candidate);
      if (!file.existsSync()) continue;
      final image = pw.MemoryImage(await file.readAsBytes());
      return pw.Container(
        margin: const pw.EdgeInsets.symmetric(vertical: 14),
        alignment: pw.Alignment.center,
        child: pw.ClipRRect(
          horizontalRadius: 12,
          verticalRadius: 12,
          child: pw.Image(image, height: 220),
        ),
      );
    }
    return null;
  }
}
