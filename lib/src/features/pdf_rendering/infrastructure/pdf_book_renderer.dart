import 'dart:io';

import 'package:dallel_builder/src/features/book_content/domain/entities/book_block.dart';
import 'package:dallel_builder/src/features/book_content/domain/entities/book_chapter.dart';
import 'package:dallel_builder/src/features/book_content/domain/entities/book_project.dart';
import 'package:dallel_builder/src/features/book_content/domain/entities/toc_item.dart';
import 'package:dallel_builder/src/features/pdf_rendering/infrastructure/pdf_toc_builder.dart';
import 'package:dallel_builder/src/features/pdf_rendering/presentation/theme/pdf_page_theme.dart';
import 'package:dallel_builder/src/features/pdf_rendering/presentation/theme/pdf_theme.dart';
import 'package:dallel_builder/src/features/pdf_rendering/presentation/widgets/pdf_chapter_divider_widget.dart';
import 'package:dallel_builder/src/features/pdf_rendering/presentation/widgets/pdf_footer_widget.dart';
import 'package:dallel_builder/src/features/pdf_rendering/presentation/widgets/pdf_header_widget.dart';
import 'package:dallel_builder/src/features/pdf_rendering/presentation/widgets/pdf_widget_factory.dart';
import 'package:path/path.dart' as p;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class PdfBookRenderer {
  PdfBookRenderer({required this.projectRoot, required this.theme})
      : pageThemeFactory = DallelPdfPageThemeFactory(theme),
        widgetFactory = PdfWidgetFactory(theme),
        header = PdfHeaderWidget(theme),
        footer = PdfFooterWidget(theme),
        chapterDivider = PdfChapterDividerWidget(theme);

  final String projectRoot;
  final DallelPdfTheme theme;
  final DallelPdfPageThemeFactory pageThemeFactory;
  final PdfWidgetFactory widgetFactory;
  final PdfHeaderWidget header;
  final PdfFooterWidget footer;
  final PdfChapterDividerWidget chapterDivider;

  Future<File> render(BookProject book, {String outputPath = 'build/dallel-amanet-elser.pdf'}) async {
    final doc = pw.Document(
      title: book.title,
      author: book.author,
      subject: book.subtitle,
      creator: 'Dallel Builder',
    );

    await _addCover(doc, book);
    _addTableOfContents(doc, book, const PdfTocBuilder().build(book));

    final contentChapters = book.chapters.where((chapter) => !chapter.id.startsWith('00-cover')).toList();
    for (var i = 0; i < contentChapters.length; i++) {
      final chapter = contentChapters[i];
      _addChapterDivider(doc, chapter, index: i);
      await _addChapterContent(doc, chapter);
    }

    final out = File(p.join(projectRoot, outputPath));
    await out.parent.create(recursive: true);
    await out.writeAsBytes(await doc.save());
    return out;
  }

  Future<void> _addCover(pw.Document doc, BookProject book) async {
    final coverFile = File(p.join(projectRoot, book.coverImage));
    pw.MemoryImage? cover;
    if (coverFile.existsSync()) cover = pw.MemoryImage(await coverFile.readAsBytes());

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (_) => pw.Stack(
          children: [
            pw.Positioned.fill(
              child: cover != null ? pw.Image(cover, fit: pw.BoxFit.cover) : pw.Container(color: theme.colors.pageBackground),
            ),
          ],
        ),
      ),
    );
  }

  void _addTableOfContents(pw.Document doc, BookProject book, List<TocItem> toc) {
    doc.addPage(
      pw.MultiPage(
        pageTheme: pageThemeFactory.build(margin: const pw.EdgeInsets.fromLTRB(44, 54, 44, 54)),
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
                for (final item in toc) ...[
                  _tocLevelOne(item.title),
                  for (final child in item.children) _tocLevelTwo(child.title),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _tocLevelOne(String title) => pw.Container(
        margin: const pw.EdgeInsets.only(bottom: 8, top: 6),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.end,
          children: [
            pw.Expanded(child: pw.Text(title, textAlign: pw.TextAlign.right, style: theme.bodyBold)),
            pw.SizedBox(width: 8),
            pw.Container(width: 8, height: 8, decoration: pw.BoxDecoration(color: theme.colors.green, shape: pw.BoxShape.circle)),
          ],
        ),
      );

  pw.Widget _tocLevelTwo(String title) => pw.Container(
        margin: const pw.EdgeInsets.only(bottom: 4, right: 18),
        child: pw.Text(title, textAlign: pw.TextAlign.right, style: theme.body),
      );

  void _addChapterDivider(pw.Document doc, BookChapter chapter, {required int index}) {
    final parts = chapter.title.split('—');
    final title = parts.first.trim();
    final subtitle = parts.length > 1 ? parts.sublist(1).join('—').trim() : '';
    final bgColors = [theme.colors.h1Background1, theme.colors.h1Background2, theme.colors.h1Background3];
    doc.addPage(
      pw.Page(
        pageTheme: pageThemeFactory.build(margin: pw.EdgeInsets.zero),
        build: (_) => chapterDivider.build(title, subtitle, backgroundColor: bgColors[index % bgColors.length]),
      ),
    );
  }

  Future<void> _addChapterContent(pw.Document doc, BookChapter chapter) async {
    final renderedBlocks = <pw.Widget>[];
    for (var i = 0; i < chapter.blocks.length; i++) {
      final block = chapter.blocks[i];
      if (i == 0 && block is HeadingBlock && block.level == 1) continue;
      if (block is ImageBlock) {
        final image = await _buildImage(block);
        if (image != null) renderedBlocks.add(image);
      } else {
        renderedBlocks.add(widgetFactory.build(block));
      }
    }

    doc.addPage(
      pw.MultiPage(
        pageTheme: pageThemeFactory.build(),
        maxPages: 1000,
        header: (context) => header.build(context, chapter),
        footer: footer.build,
        build: (_) => [
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: renderedBlocks),
          ),
        ],
      ),
    );
  }

  Future<pw.Widget?> _buildImage(ImageBlock block) async {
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
