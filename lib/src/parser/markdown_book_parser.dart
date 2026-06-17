import 'dart:convert';
import 'dart:io';

import 'package:dallel_builder/src/models/book_models.dart';
import 'package:path/path.dart' as p;

class MarkdownBookParser {

  MarkdownBookParser(String rootPath)
      : projectRoot = Directory(rootPath),
        contentDir = Directory(p.join(rootPath, 'content'));
  final Directory projectRoot;
  final Directory contentDir;

  Future<BookProject> load() async {
    final manifestFile = File(p.join(contentDir.path, 'book.json'));
    var manifest = <String, dynamic>{};

    if ( manifestFile.existsSync()) {
      manifest = jsonDecode(await manifestFile.readAsString()) as Map<String, dynamic>;
    }

    final files = await _resolveContentFiles(manifest);
    final chapters = <BookChapter>[];

    for (final file in files) {
      final text = await file.readAsString();
      final blocks = parseMarkdown(text, currentFile: file.path);
      final title = _firstHeading(blocks) ?? _titleFromFile(file.path);
      chapters.add(
        BookChapter(
          id: p.basenameWithoutExtension(file.path),
          title: title,
          sourcePath: file.path,
          blocks: blocks,
        ),
      );
    }

    return BookProject(
      title: (manifest['title'] as String?) ?? 'دليل أمانة السر الكشفية',
      subtitle: (manifest['subtitle'] as String?) ?? 'منهجية موحّدة لأمناء السر في الكشاف المسلم',
      author: (manifest['author'] as String?) ?? 'الكشاف المسلم',
      coverImage: (manifest['coverImage'] as String?) ?? 'assets/images/cover.png',
      chapters: chapters,
    );
  }

  Future<List<File>> _resolveContentFiles(Map<String, dynamic> manifest) async {
    final chapters = manifest['chapters'] as List?;
    if (chapters != null && chapters.isNotEmpty) {
      return chapters.map((entry) {
        if (entry is String) {
          return File(p.join(projectRoot.path, entry));
        }
        if (entry is Map<String, dynamic>) {
          final file = entry['file'] as String;
          return File(p.join(contentDir.path, file));
        }
        throw FormatException('Unsupported chapter manifest entry: $entry');
      }).toList();
    }

    final files = await contentDir
        .list()
        .where((entity) => entity is File && entity.path.endsWith('.md'))
        .cast<File>()
        .toList();
    files.sort((a, b) => p.basename(a.path).compareTo(p.basename(b.path)));
    return files;
  }

  List<BookBlock> parseMarkdown(String text, {required String currentFile}) {
    final blocks = <BookBlock>[];
    final lines = const LineSplitter().convert(text.replaceAll('\r\n', '\n'));
    final paragraph = <String>[];
    final listItems = <String>[];
    var inCallout = false;
    var calloutKind = 'note';
    final calloutLines = <String>[];

    void flushParagraph() {
      if (paragraph.isNotEmpty) {
        blocks.add(ParagraphBlock(_cleanInline(paragraph.join(' '))));
        paragraph.clear();
      }
    }

    void flushList() {
      if (listItems.isNotEmpty) {
        blocks.add(ListBlock(List<String>.from(listItems)));
        listItems.clear();
      }
    }

    for (final rawLine in lines) {
      final line = rawLine.trimRight();
      final trimmed = line.trim();

      if (inCallout) {
        if (trimmed == ':::') {
          blocks.add(CalloutBlock(kind: calloutKind, text: _cleanInline(calloutLines.join('\n'))));
          calloutLines.clear();
          inCallout = false;
          continue;
        }
        calloutLines.add(line);
        continue;
      }

      if (trimmed.isEmpty) {
        flushParagraph();
        flushList();
        continue;
      }

      if (trimmed.startsWith(':::')) {
        flushParagraph();
        flushList();
        inCallout = true;
        calloutKind = trimmed.substring(3).trim().replaceAll(RegExp('[{}.]'), '');
        if (calloutKind.isEmpty) calloutKind = 'note';
        continue;
      }

      if (trimmed == '<!-- page break -->' || trimmed == '---pagebreak---') {
        flushParagraph();
        flushList();
        blocks.add(const PageBreakBlock());
        continue;
      }

      final imageMatch = RegExp(r'^!\[(.*?)\]\((.*?)\)').firstMatch(trimmed);
      if (imageMatch != null) {
        flushParagraph();
        flushList();
        blocks.add(ImageBlock(path: imageMatch.group(2)!.trim(), alt: imageMatch.group(1)!.trim()));
        continue;
      }

      final headingMatch = RegExp(r'^(#{1,6})\s+(.+)$').firstMatch(trimmed);
      if (headingMatch != null) {
        flushParagraph();
        flushList();
        final level = headingMatch.group(1)!.length;
        final headingText = _cleanInline(headingMatch.group(2)!.trim());
        blocks.add(HeadingBlock(level, headingText));
        continue;
      }

      if (trimmed.startsWith('>')) {
        flushParagraph();
        flushList();
        blocks.add(QuoteBlock(_cleanInline(trimmed.replaceFirst(RegExp(r'^>\s*'), ''))));
        continue;
      }

      final listMatch = RegExp(r'^[-*•]\s+(.+)$').firstMatch(trimmed);
      if (listMatch != null) {
        flushParagraph();
        listItems.add(_cleanInline(listMatch.group(1)!));
        continue;
      }

      paragraph.add(trimmed);
    }

    flushParagraph();
    flushList();
    return blocks;
  }

  String? _firstHeading(List<BookBlock> blocks) {
    for (final block in blocks) {
      if (block is HeadingBlock) return block.text;
    }
    return null;
  }

  String _titleFromFile(String path) => p.basenameWithoutExtension(path).replaceAll('-', ' ');

  String _cleanInline(String input) {
    return input
        .replaceAll(RegExp(r'\*\*(.*?)\*\*'), r'$1')
        .replaceAll(RegExp('__(.*?)__'), r'$1')
        .replaceAll(RegExp('`([^`]*)`'), r'$1')
        .replaceAll(RegExp(r'\[(.*?)\]\((.*?)\)'), r'$1')
        .replaceAll('&nbsp;', ' ')
        .trim();
  }
}
