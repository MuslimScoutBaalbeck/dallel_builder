import 'package:dallel_builder/src/domain/entities/book_block.dart';
import 'package:dallel_builder/src/domain/entities/book_chapter.dart';
import 'package:dallel_builder/src/infrastructure/content/front_matter.dart';
import 'package:dallel_builder/src/shared/slug.dart';

class MarkdownBookParser {
  BookChapter parseChapter({
    required String id,
    required String sourcePath,
    required String markdown,
  }) {
    final parsed = parseFrontMatter(markdown);
    final lines = parsed.body.replaceAll('\r\n', '\n').split('\n');
    final blocks = <BookBlock>[];
    final paragraph = <String>[];
    final listItems = <String>[];
    var listOrdered = false;
    String? calloutKind;
    final calloutLines = <String>[];

    void flushParagraph() {
      final text = paragraph.join(' ').trim();
      if (text.isNotEmpty) blocks.add(ParagraphBlock(_inlineClean(text)));
      paragraph.clear();
    }

    void flushList() {
      if (listItems.isNotEmpty) {
        blocks.add(ListBlock(items: List<String>.from(listItems), ordered: listOrdered));
        listItems.clear();
      }
    }

    void flushCallout() {
      if (calloutKind != null) {
        blocks.add(CalloutBlock(kind: calloutKind!, text: calloutLines.join('\n').trim()));
        calloutKind = null;
        calloutLines.clear();
      }
    }

    for (final rawLine in lines) {
      final line = rawLine.trimRight();
      final trimmed = line.trim();

      if (calloutKind != null) {
        if (trimmed == ':::') {
          flushCallout();
        } else {
          calloutLines.add(_inlineClean(trimmed));
        }
        continue;
      }

      if (trimmed.startsWith(':::')) {
        flushParagraph();
        flushList();
        calloutKind = trimmed.replaceFirst(':::', '').trim();
        if (calloutKind!.isEmpty) calloutKind = 'note';
        continue;
      }

      if (_isPageBreak(trimmed)) {
        flushParagraph();
        flushList();
        blocks.add(const PageBreakBlock());
        continue;
      }

      final image = RegExp(r'^!\[(.*?)\]\((.*?)\)').firstMatch(trimmed);
      if (image != null) {
        flushParagraph();
        flushList();
        blocks.add(ImageBlock(alt: image.group(1) ?? '', path: image.group(2) ?? ''));
        continue;
      }

      final heading = RegExp(r'^(#{1,6})\s+(.+)$').firstMatch(trimmed);
      if (heading != null) {
        flushParagraph();
        flushList();
        final level = heading.group(1)!.length;
        final text = _inlineClean(heading.group(2)!.trim());
        blocks.add(HeadingBlock(level: level, text: text, id: slugify(text)));
        continue;
      }

      if (trimmed.startsWith('>')) {
        flushParagraph();
        flushList();
        blocks.add(QuoteBlock(_inlineClean(trimmed.replaceFirst('>', '').trim())));
        continue;
      }

      final unordered = RegExp(r'^[-*]\s+(.+)$').firstMatch(trimmed);
      final ordered = RegExp(r'^\d+[.)]\s+(.+)$').firstMatch(trimmed);
      if (unordered != null || ordered != null) {
        flushParagraph();
        final isOrdered = ordered != null;
        if (listItems.isNotEmpty && listOrdered != isOrdered) flushList();
        listOrdered = isOrdered;
        listItems.add(_inlineClean((unordered ?? ordered)!.group(1)!.trim()));
        continue;
      }

      if (trimmed.isEmpty) {
        flushParagraph();
        flushList();
        continue;
      }

      paragraph.add(trimmed);
    }

    flushCallout();
    flushParagraph();
    flushList();

    HeadingBlock? firstH1;
    for (final block in blocks) {
      if (block is HeadingBlock && block.level == 1) {
        firstH1 = block;
        break;
      }
    }

    return BookChapter(
      id: id,
      title: parsed.metadata['title'] ?? firstH1?.text ?? id,
      subtitle: parsed.metadata['subtitle'],
      sourcePath: sourcePath,
      blocks: blocks,
      backgroundColor: parsed.metadata['backgroundColor'],
      backgroundImage: parsed.metadata['backgroundImage'],
    );
  }

  bool _isPageBreak(String line) {
    return line == '---page---' ||
        line == '[[page-break]]' ||
        line == '<!-- page-break -->' ||
        line == r'\pagebreak';
  }

  String _inlineClean(String input) {
    return input
        .replaceAllMapped(RegExp(r'\*\*(.*?)\*\*'), (m) => m.group(1) ?? '')
        .replaceAllMapped(RegExp('_(.*?)_'), (m) => m.group(1) ?? '')
        .replaceAllMapped(RegExp('`(.*?)`'), (m) => m.group(1) ?? '')
        .trim();
  }
}
