import 'dart:convert';
import 'dart:io';

import 'package:dallel_builder/src/core/html/html_escape.dart';
import 'package:dallel_builder/src/core/release/release_links.dart';
import 'package:dallel_builder/src/features/book_content/domain/entities/book_chapter.dart';
import 'package:dallel_builder/src/features/book_content/domain/entities/book_project.dart';
import 'package:dallel_builder/src/features/book_content/domain/entities/toc_item.dart';
import 'package:dallel_builder/src/features/html_rendering/infrastructure/html_toc_builder.dart';
import 'package:dallel_builder/src/features/html_rendering/presentation/styles/html_book_css.dart';
import 'package:dallel_builder/src/features/html_rendering/presentation/widgets/html_widget_factory.dart';
import 'package:path/path.dart' as p;

class HtmlBookRenderer {
  const HtmlBookRenderer({required this.projectRoot, this.repository = 'MuslimScoutBaalbeck/dallel_builder'});

  final String projectRoot;
  final String repository;

  Future<Directory> render(BookProject book, {required String outputDir, String? releaseVersion}) async {
    final out = Directory(p.join(projectRoot, outputDir));
    if (out.existsSync()) await out.delete(recursive: true);
    await out.create(recursive: true);
    await Directory(p.join(out.path, 'pages')).create(recursive: true);
    await Directory(p.join(out.path, 'assets', 'images')).create(recursive: true);
    await Directory(p.join(out.path, 'styles')).create(recursive: true);

    await _copyAssets(out);
    await File(p.join(out.path, 'styles', 'book.css')).writeAsString(const HtmlBookCss().build());

    final release = ReleaseLinks(repository: repository, version: releaseVersion);
    final toc = const HtmlTocBuilder().build(book);
    await File(p.join(out.path, 'downloads.json')).writeAsString(const JsonEncoder.withIndent('  ').convert(release.toJson()));

    final chapters = book.chapters.where((c) => !c.id.startsWith('00-cover')).toList();
    for (var i = 0; i < chapters.length; i++) {
      final chapter = chapters[i];
      final html = _chapterPage(
        book: book,
        chapter: chapter,
        toc: toc,
        release: release,
        previous: i == 0 ? null : chapters[i - 1],
        next: i == chapters.length - 1 ? null : chapters[i + 1],
      );
      await File(p.join(out.path, 'pages', '${chapter.id}.html')).writeAsString(html);
    }

    final index = _indexPage(book: book, toc: toc, release: release);
    await File(p.join(out.path, 'index.html')).writeAsString(index);
    await File(p.join(out.path, '.nojekyll')).writeAsString('');
    return out;
  }

  Future<void> _copyAssets(Directory out) async {
    final images = Directory(p.join(projectRoot, 'assets', 'images'));
    if (images.existsSync()) {
      await for (final entity in images.list(recursive: true)) {
        if (entity is! File) continue;
        final rel = p.relative(entity.path, from: images.path);
        final dest = File(p.join(out.path, 'assets', 'images', rel));
        await dest.parent.create(recursive: true);
        await entity.copy(dest.path);
      }
    }
  }

  String _indexPage({required BookProject book, required List<TocItem> toc, required ReleaseLinks release}) {
    return _layout(
      title: book.title,
      book: book,
      toc: toc,
      release: release,
      rootPage: true,
      content: '''
<section class="cover-page" style="background-image:url('${htmlEscape(book.coverImage)}')">
  <div class="cover-card">
    <h1>${htmlEscape(book.title)}</h1>
    <p>${htmlEscape(book.subtitle)}</p>
    <p class="author">${htmlEscape(book.author)}</p>
  </div>
</section>
<section class="toc-card"><h2>المحتويات</h2>${_tocHtml(toc)}</section>
''',
    );
  }

  String _chapterPage({
    required BookProject book,
    required BookChapter chapter,
    required List<TocItem> toc,
    required ReleaseLinks release,
    BookChapter? previous,
    BookChapter? next,
  }) {
    const factory = HtmlWidgetFactory();
    final body = chapter.blocks.map(factory.build).join('\n');
    final bgStyle = _backgroundStyle(chapter.backgroundColor, chapter.backgroundImage);
    return _layout(
      title: chapter.title,
      book: book,
      toc: toc,
      release: release,
      rootPage: false,
      content: '''
<article class="book-page"$bgStyle>
  <div class="page-inner">
    $body
    ${_nextPrev(previous: previous, next: next)}
  </div>
</article>
''',
    );
  }

  String _backgroundStyle(String? color, String? image) {
    final parts = <String>[];
    if (color != null && color.trim().isNotEmpty) parts.add('background-color:${htmlEscape(color)}');
    if (image != null && image.trim().isNotEmpty) parts.add("background-image:url('../${htmlEscape(image)}')");
    return parts.isEmpty ? '' : ' style="${parts.join(';')}"';
  }

  String _nextPrev({BookChapter? previous, BookChapter? next}) {
    final prev = previous == null ? '<span></span>' : '<a href="${htmlEscape(previous.id)}.html">→ ${htmlEscape(previous.title)}</a>';
    final nxt = next == null ? '<span></span>' : '<a href="${htmlEscape(next.id)}.html">${htmlEscape(next.title)} ←</a>';
    return '<nav class="nav-next-prev">$prev$nxt</nav>';
  }

  String _layout({
    required String title,
    required BookProject book,
    required List<TocItem> toc,
    required ReleaseLinks release,
    required String content,
    required bool rootPage,
  }) {
    final prefix = rootPage ? '' : '../';
    final downloadButton = release.pdfUrl == null ? '' : '<a class="download" href="${htmlEscape(release.pdfUrl)}">تحميل PDF ${htmlEscape(release.version)}</a>';
    return '''
    <!doctype html>
<html lang="ar" dir="rtl">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>${htmlEscape(title)}</title>
  <link rel="stylesheet" href="${prefix}styles/book.css">
</head>
<body>
  <aside class="sidebar">
    <a class="brand" href="${prefix}index.html">${htmlEscape(book.title)}</a>
    $downloadButton
    <nav>${_tocHtml(toc, prefix: prefix)}</nav>
  </aside>
  <main>$content</main>
</body>
</html>''';
  }

  String _tocHtml(List<TocItem> toc, {String prefix = ''}) {
    final buffer = StringBuffer('<ol class="toc">');
    for (final item in toc) {
      buffer.write('<li><a href="${prefix}pages/${htmlEscape(item.anchor)}.html">${htmlEscape(item.title)}</a>');
      if (item.children.isNotEmpty) {
        buffer.write('<ol>');
        for (final child in item.children) {
          buffer.write('<li><a href="${prefix}pages/${htmlEscape(item.anchor)}.html#${htmlEscape(child.anchor)}">${htmlEscape(child.title)}</a></li>');
        }
        buffer.write('</ol>');
      }
      buffer.write('</li>');
    }
    buffer.write('</ol>');
    return buffer.toString();
  }
}
