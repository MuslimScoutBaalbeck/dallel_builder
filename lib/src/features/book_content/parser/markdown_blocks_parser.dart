import 'package:dallel_builder/src/core/utils/slug.dart';
import 'package:dallel_builder/src/features/book_content/domain/entities/book_block.dart';

class MarkdownBlocksParser {
  const MarkdownBlocksParser();

  List<BookBlock> parse(String markdown) {
    final lines = markdown.replaceAll('\r\n', '\n').split('\n');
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

      if (trimmed == '---page---' || trimmed == '<!-- pagebreak -->') {
        flushParagraph();
        flushList();
        blocks.add(const PageBreakBlock());
        continue;
      }

      if (trimmed.isEmpty) {
        flushParagraph();
        flushList();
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

      final image = RegExp(r'^!\[(.*?)\]\((.*?)\)').firstMatch(trimmed);
      if (image != null) {
        flushParagraph();
        flushList();
        blocks.add(ImageBlock(path: image.group(2)!.trim(), alt: image.group(1)!.trim()));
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
        listOrdered = ordered != null;
        listItems.add(_inlineClean((unordered ?? ordered)!.group(1)!.trim()));
        continue;
      }

      paragraph.add(trimmed);
    }

    flushParagraph();
    flushList();
    flushCallout();
    return blocks;
  }

  String _inlineClean(String text) {
    return text
        .replaceAll(RegExp(r'\*\*(.*?)\*\*'), r'$1')
        .replaceAll(RegExp('__(.*?)__'), r'$1')
        .replaceAll(RegExp('`(.*?)`'), r'$1')
        .trim();
  }
}
