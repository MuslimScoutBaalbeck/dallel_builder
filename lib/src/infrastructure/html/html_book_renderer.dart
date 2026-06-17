import 'dart:convert';
import 'dart:io';

import 'package:dallel_builder/src/domain/entities/book_chapter.dart';
import 'package:dallel_builder/src/domain/entities/book_project.dart';
import 'package:dallel_builder/src/domain/entities/table_of_contents.dart';
import 'package:dallel_builder/src/infrastructure/html/html_escape.dart';
import 'package:dallel_builder/src/infrastructure/html/html_toc_builder.dart';
import 'package:dallel_builder/src/presentation/html/widgets/html_widget_factory.dart';
import 'package:path/path.dart' as p;

class HtmlBookRenderer {
  const HtmlBookRenderer({required this.projectRoot});

  final String projectRoot;

  Future<Directory> render(
    BookProject book, {
    required String outputDir,
    String? releaseVersion,
  }) async {
    final out = Directory(p.join(projectRoot, outputDir));
    if (out.existsSync()) await out.delete(recursive: true);
    await out.create(recursive: true);
    await Directory(p.join(out.path, 'pages')).create(recursive: true);
    await Directory(p.join(out.path, 'assets', 'images')).create(recursive: true);
    await Directory(p.join(out.path, 'styles')).create(recursive: true);

    await _copyAssets(out);
    await File(p.join(out.path, 'styles', 'book.css')).writeAsString(_css());

    final toc = const HtmlTocBuilder().build(book);
    await File(p.join(out.path, 'downloads.json')).writeAsString(
      const JsonEncoder.withIndent('  ').convert(_downloads(releaseVersion)),
    );

    final chapters = book.chapters.where((c) => !c.id.startsWith('00-cover')).toList();
    for (final chapter in chapters) {
      final html = _chapterPage(book, chapter, toc, releaseVersion);
      await File(p.join(out.path, 'pages', '${chapter.id}.html')).writeAsString(html);
    }

    final index = _indexPage(book, toc, releaseVersion);
    await File(p.join(out.path, 'index.html')).writeAsString(index);
    await File(p.join(out.path, '.nojekyll')).writeAsString('');
    return out;
  }

  Map<String, String?> _downloads(String? releaseVersion) {
    if (releaseVersion == null || releaseVersion.trim().isEmpty) return {'version': null, 'pdf': null, 'htmlZip': null};
    const repo = 'MuslimScoutBaalbeck/dallel_builder';
    return {
      'version': releaseVersion,
      'pdf': 'https://github.com/$repo/releases/download/$releaseVersion/dallel-amanet-elser-$releaseVersion.pdf',
      'htmlZip': 'https://github.com/$repo/releases/download/$releaseVersion/dallel-amanet-elser-html-$releaseVersion.zip',
    };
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

  String _indexPage(BookProject book, List<TocItem> toc, String? releaseVersion) {
    return _layout(
      title: book.title,
      book: book,
      toc: toc,
      releaseVersion: releaseVersion,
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

  String _chapterPage(
      BookProject book,
      BookChapter chapter,
      List<TocItem> toc,
      String? releaseVersion,
      ) {
    const factory = HtmlWidgetFactory();
    final body = chapter.blocks.map(factory.build).join('\n');

    final bgStyle = _backgroundStyle(
      chapter.backgroundColor,
      chapter.backgroundImage,
    );

    return _layout(
      title: chapter.title,
      book: book,
      toc: toc,
      releaseVersion: releaseVersion,
      content: '''
<article class="book-page"$bgStyle>
  <div class="page-inner">
    $body
  </div>
</article>
''',
    );
  }

  String _backgroundStyle(String? color, String? image) {
    final parts = <String>[];
    if (color != null && color.isNotEmpty) parts.add('background-color:${htmlEscape(color)}');
    if (image != null && image.isNotEmpty) parts.add("background-image:url('${htmlEscape(image)}')");
    return parts.isEmpty ? '' : ' style="${parts.join(';')}"';
  }

  String _layout({
    required String title,
    required BookProject book,
    required List<TocItem> toc,
    required String content,
    String? releaseVersion,
  }) {
    final downloads = _downloads(releaseVersion);
    final downloadButton = downloads['pdf'] == null
        ? ''
        : '<a class="download" href="${downloads['pdf']}">تحميل PDF ${htmlEscape(releaseVersion!)}</a>';
    return '''
    <!doctype html>
<html lang="ar" dir="rtl">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>${htmlEscape(title)}</title>
  <link rel="stylesheet" href="${_assetPrefix(title == book.title)}styles/book.css">
</head>
<body>
  <aside class="sidebar">
    <a class="brand" href="${_assetPrefix(title == book.title)}index.html">${htmlEscape(book.title)}</a>
    $downloadButton
    <nav>${_tocHtml(toc, prefix: title == book.title ? '' : '../')}</nav>
  </aside>
  <main>$content</main>
</body>
</html>''';
  }

  String _assetPrefix(bool rootPage) => rootPage ? '' : '../';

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

  String _css() => '''
@font-face{font-family:Tajawal;src:local("Tajawal");font-weight:400}
:root{--bg:#f6f2e8;--green:#33593f;--text:#272727;--line:#33593f;--paper:#fffaf0}
*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--text);font-family:Tajawal,system-ui,sans-serif;line-height:1.75;display:grid;grid-template-columns:300px 1fr;direction:rtl}.sidebar{position:sticky;top:0;height:100vh;overflow:auto;background:#e9e2d3;border-left:1px solid rgba(51,89,63,.25);padding:22px}.brand{display:block;color:var(--green);font-weight:800;text-decoration:none;margin-bottom:18px}.download{display:block;background:var(--green);color:white;text-decoration:none;text-align:center;border-radius:10px;padding:10px;margin:12px 0}.toc{padding-right:20px}.toc a{color:var(--text);text-decoration:none}.toc ol{padding-right:18px;font-size:.92rem}main{padding:40px}.cover-page,.book-page{min-height:calc(100vh - 80px);background-color:var(--bg);background-size:cover;background-position:center;border-radius:24px;box-shadow:0 20px 60px rgba(0,0,0,.08);padding:44px}.cover-card,.page-inner,.toc-card{background:rgba(246,242,232,.92);border-radius:20px;padding:34px;max-width:920px;margin:auto}.cover-card{text-align:center;margin-top:18vh}h1{font-size:4.2rem;line-height:1.1;color:var(--green);text-align:center;background:#e3eadf;border-radius:24px;padding:30px}h2{font-size:1.35rem;color:var(--green);border-bottom:2px solid var(--green);padding-bottom:8px;margin-top:32px}h3{font-size:1.18rem;color:var(--green);margin-top:24px}p,li{font-size:1.06rem}.callout,blockquote{background:#ede6d8;border:1px solid var(--green);border-radius:14px;padding:14px 18px;margin:18px 0}.callout strong{color:var(--green)}figure{text-align:center}img{max-width:100%;border-radius:18px}.page-break{break-after:page;border-top:2px dashed rgba(51,89,63,.35);margin:30px 0}@media(max-width:900px){body{display:block}.sidebar{position:relative;height:auto}.cover-page,.book-page{border-radius:0}main{padding:0}}
''';
}
