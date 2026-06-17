import 'dart:io';

import 'package:dallel_builder/src/models/book_models.dart';
import 'package:dallel_builder/src/pdf/pdf_theme.dart';
import 'package:dallel_builder/src/pdf/pdf_widgets.dart';
import 'package:path/path.dart' as p;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class DallelPdfRenderer {
  DallelPdfRenderer({
    required this.projectRoot,
    required this.theme,
  });

  final String projectRoot;
  final DallelPdfTheme theme;

  late final DallelPdfWidgets widgets = DallelPdfWidgets(theme);

  Future<File> render(
      BookProject book, {
        String outputPath = 'build/dallel-amanet-elser.pdf',
      }) async {
    final doc = pw.Document(
      title: book.title,
      author: book.author,
      subject: book.subtitle,
      creator: 'Dallel PDF Widgets Builder',
    );

    await _addCover(doc, book);
    _addTableOfContents(doc, book);

    final contentChapters = book.chapters
        .where((chapter) => !chapter.id.startsWith('00-cover'))
        .toList();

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

  pw.PageTheme _pageTheme({
    pw.EdgeInsets margin = const pw.EdgeInsets.fromLTRB(42, 58, 42, 58),
  }) {
    return pw.PageTheme(
      pageFormat: PdfPageFormat.a4,
      margin: margin,
      textDirection: pw.TextDirection.rtl,
      theme: pw.ThemeData.withFont(
        base: theme.medium,
        bold: theme.bold,
      ),
      buildBackground: (context) => widgets.pageBackground(),
    );
  }

  Future<void> _addCover(pw.Document doc, BookProject book) async {
    final coverPath = p.join(projectRoot, book.coverImage);
    final coverFile = File(coverPath);

    pw.MemoryImage? cover;
    if (coverFile.existsSync()) {
      cover = pw.MemoryImage(await coverFile.readAsBytes());
    }

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (context) {
          return widgets.rtl(
            pw.Stack(
              children: [
                pw.Positioned.fill(
                  child: cover != null
                      ? pw.Image(cover, fit: pw.BoxFit.cover)
                      : pw.Container(color: theme.pageBackground),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _addTableOfContents(pw.Document doc, BookProject book) {
    final chapters = book.chapters
        .where((chapter) => !chapter.id.startsWith('00-cover'))
        .toList();

    doc.addPage(
      pw.MultiPage(
        pageTheme: _pageTheme(
          margin: const pw.EdgeInsets.fromLTRB(44, 54, 44, 54),
        ),
        maxPages: 50,
        footer: _footer,
        build: (context) => [
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                pw.Container(
                  alignment: pw.Alignment.centerRight,
                  padding: const pw.EdgeInsets.only(bottom: 8),
                  decoration: pw.BoxDecoration(
                    border: pw.Border(
                      bottom: pw.BorderSide(color: theme.green, width: 1.5),
                    ),
                  ),
                  child: pw.Text(
                    'المحتويات',
                    textAlign: pw.TextAlign.right,
                    style: theme.h2,
                  ),
                ),
                pw.SizedBox(height: 22),
                for (final chapter in chapters)
                  pw.Container(
                    margin: const pw.EdgeInsets.only(bottom: 10),
                    padding: const pw.EdgeInsets.only(bottom: 8),
                    decoration: pw.BoxDecoration(
                      border: pw.Border(
                        bottom: pw.BorderSide(
                          color: PdfColor.fromHex('#d8d0c2'),
                          width: .5,
                        ),
                      ),
                    ),
                    child:
                    pw.Directionality(
                      textDirection: pw.TextDirection.rtl,
                      child:    pw.Row(
                        children: [
                          pw.Container(
                            width: 8,
                            height: 8,
                            decoration: pw.BoxDecoration(
                              color: theme.green,
                              shape: pw.BoxShape.circle,
                            ),
                          ),
                          pw.SizedBox(width: 8),
                          pw.Expanded(
                            child: pw.Text(
                              chapter.title,
                              textAlign: pw.TextAlign.right,
                              style: theme.bodyBold,
                            ),
                          ),
                        ],
                      ),
                    ),

                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _addChapterDivider(
      pw.Document doc,
      BookChapter chapter, {
        required int index,
      }) {
    final parts = chapter.title.split('—');
    final title = parts.first.trim();
    final subtitle = parts.length > 1 ? parts.sublist(1).join('—').trim() : '';

    final bgColors = <PdfColor>[
      PdfColor.fromHex('#e3eadf'),
      PdfColor.fromHex('#e9e2d3'),
      PdfColor.fromHex('#dce8e1'),
      PdfColor.fromHex('#efe7d7'),
      PdfColor.fromHex('#e6eadc'),
      PdfColor.fromHex('#e1e6df'),
    ];

    doc.addPage(
      pw.Page(
        pageTheme: _pageTheme(margin: pw.EdgeInsets.zero),
        build: (context) {
          return widgets.chapterDivider(
            title,
            subtitle,
            backgroundColor: bgColors[index % bgColors.length],
          );
        },
      ),
    );
  }

  Future<void> _addChapterContent(
      pw.Document doc,
      BookChapter chapter,
      ) async {
    final renderedBlocks = <pw.Widget>[];

    for (var i = 0; i < chapter.blocks.length; i++) {
      final block = chapter.blocks[i];

      if (i == 0 && block is HeadingBlock && block.level == 1) {
        continue;
      }

      if (block is ImageBlock) {
        final img = await _buildImage(block);
        if (img != null) renderedBlocks.add(img);
      } else {
        renderedBlocks.add(widgets.block(block, index: i));
      }
    }

    doc.addPage(
      pw.MultiPage(
        pageTheme: _pageTheme(),
        maxPages: 1000,
        header: (context) => _header(context, chapter),
        footer: _footer,
        build: (context) => [
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: renderedBlocks,
            ),
          ),
        ],
      ),
    );
  }

  Future<pw.Widget?> _buildImage(ImageBlock block) async {
    final candidates = <String>[
      p.join(projectRoot, block.path),
      p.join(projectRoot, 'assets', 'images', p.basename(block.path)),
      p.join(projectRoot, block.path.replaceAll('../', '')),
    ];

    for (final candidate in candidates) {
      final file = File(candidate);
      if (file.existsSync()) {
        final img = pw.MemoryImage(await file.readAsBytes());

        return pw.Container(
          margin: const pw.EdgeInsets.symmetric(vertical: 14),
          alignment: pw.Alignment.center,
          child: pw.ClipRRect(
            horizontalRadius: 12,
            verticalRadius: 12,
            child: pw.Image(img, height: 220),
          ),
        );
      }
    }

    return null;
  }

  pw.Widget _header(pw.Context context, BookChapter chapter) {
    return pw.Directionality(
      textDirection: pw.TextDirection.rtl,
      child: pw.Container(
        padding: const pw.EdgeInsets.only(bottom: 8),
        decoration: pw.BoxDecoration(
          border: pw.Border(
            bottom: pw.BorderSide(color: theme.green, width: .6),
          ),
        ),
        child:pw.Directionality(
          textDirection: pw.TextDirection.rtl,
          child: pw.Row(

            children: [
              pw.Expanded(
                child: pw.Text(
                  chapter.title,
                  textAlign: pw.TextAlign.right,
                  style: theme.small,
                ),
              ),
              pw.SizedBox(width: 10),
              pw.Text(
                'دليل أمانة السر الكشفية',
                style: theme.small,
              ),
            ],
          ),
        )
      ),
    );
  }

  pw.Widget _footer(pw.Context context) {
    return pw.Directionality(
      textDirection: pw.TextDirection.rtl,
      child: pw.Container(
        alignment: pw.Alignment.centerRight,
        padding: const pw.EdgeInsets.only(top: 8),
        decoration: pw.BoxDecoration(
          border: pw.Border(
            top: pw.BorderSide(
              color: PdfColor.fromHex('#d8d0c2'),
              width: .5,
            ),
          ),
        ),
        child: pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Row(

              children: [
                pw.Text('صفحة', style: theme.pageWord),
                pw.SizedBox(width: 4),
                pw.Text('${context.pageNumber}', style: theme.pageNumber),
              ],
            )
        ),
      ),
    );
  }
}
