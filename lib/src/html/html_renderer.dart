import 'dart:convert';
import 'dart:io';

import 'package:dallel_builder/src/models/book_models.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:path/path.dart' as p;

class DallelHtmlRenderer {
  const DallelHtmlRenderer(this.projectRoot);
  final String projectRoot;

  Future<File> render(BookProject book, {String outputPath = 'build/html/index.html'}) async {
    final buffer = StringBuffer()
    ..writeln('<!doctype html>')
    ..writeln('<html lang="ar" dir="rtl">')
    ..writeln('<head>')
    ..writeln('<meta charset="utf-8">')
    ..writeln('<meta name="viewport" content="width=device-width, initial-scale=1">')
    ..writeln('<title>${htmlEscape.convert(book.title)}</title>')
    ..writeln('<link rel="stylesheet" href="style.css">')
    ..writeln('</head>')
    ..writeln('<body>')
    ..writeln('<aside class="toc"><h2>المحتويات</h2><nav>');
    for (final chapter in book.chapters.where((c) => !c.id.startsWith('00-cover'))) {
      buffer.writeln('<a href="#${chapter.id}">${htmlEscape.convert(chapter.title)}</a>');
    }
    buffer..writeln('</nav></aside>')
    ..writeln('<main class="book">')
    ..writeln('<section class="cover">')
    ..writeln('<img src="../../${htmlEscape.convert(book.coverImage)}" alt="غلاف الدليل">')
    ..writeln('<div class="cover-card"><h1>${htmlEscape.convert(book.title)}</h1><p>${htmlEscape.convert(book.subtitle)}</p><span>${htmlEscape.convert(book.author)}</span></div>')
    ..writeln('</section>');

    for (final chapter in book.chapters.where((c) => !c.id.startsWith('00-cover'))) {
      final markdown = await File(chapter.sourcePath).readAsString();
      final html = md.markdownToHtml(markdown, extensionSet: md.ExtensionSet.gitHubFlavored);
      buffer.writeln('<section class="chapter" id="${chapter.id}">$html</section>');
    }

    buffer.writeln('</main><script src="search.js"></script></body></html>');

    final out = File(p.join(projectRoot, outputPath));
    await out.parent.create(recursive: true);
    await out.writeAsString(buffer.toString());
    await _writeAssets(out.parent);
    return out;
  }

  Future<void> _writeAssets(Directory dir) async {
    await File(p.join(dir.path, 'style.css')).writeAsString(_css);
    await File(p.join(dir.path, 'search.js')).writeAsString(_js);
  }
}

const _css = '''
@import url('https://fonts.googleapis.com/css2?family=Tajawal:wght@400;500;700;800;900&display=swap');
:root{--green:#143d32;--green2:#1f5a48;--gold:#c9a24a;--paper:#fffaf0;--cream:#f6edda;--text:#263238}
*{box-sizing:border-box}body{margin:0;direction:rtl;text-align:right;font-family:Tajawal,system-ui,sans-serif;background:linear-gradient(180deg,var(--cream),#fff);color:var(--text);line-height:1.9}.toc{position:fixed;inset-block:0;inset-inline-start:0;width:310px;overflow:auto;background:#0f3028;color:white;padding:28px 22px}.toc h2{color:#f6df9e}.toc a{display:block;color:white;text-decoration:none;padding:8px 0;border-bottom:1px solid rgba(255,255,255,.11)}.book{margin-inline-start:310px;padding:34px;max-width:1050px}.cover,.chapter{background:rgba(255,250,240,.94);border:1px solid rgba(201,162,74,.35);border-radius:24px;margin:0 0 28px;padding:36px;box-shadow:0 20px 55px rgba(20,61,50,.10)}.cover{position:relative;min-height:640px;display:grid;place-items:center;overflow:hidden}.cover img{position:absolute;inset:0;width:100%;height:100%;object-fit:cover;opacity:.8}.cover-card{position:relative;background:rgba(255,250,240,.9);border:1px solid var(--gold);border-radius:22px;padding:38px;text-align:center;max-width:680px}.cover h1{font-size:48px;color:var(--green)}h1,h2,h3{color:var(--green)}h1{border-bottom:3px solid var(--gold);padding-bottom:10px}h2{color:var(--green2);margin-top:34px}img{max-width:100%;border-radius:18px}blockquote{border-right:7px solid var(--gold);margin:20px 0;padding:14px 18px;background:#fff5dd;border-radius:14px}@media(max-width:900px){.toc{position:relative;width:auto}.book{margin:0;padding:18px}.cover,.chapter{padding:22px}}
''';

const _js = '''
// Reserved for search/highlight behavior.
''';
