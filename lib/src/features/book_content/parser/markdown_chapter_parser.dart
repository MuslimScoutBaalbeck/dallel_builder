import 'package:dallel_builder/src/features/book_content/domain/entities/book_block.dart';
import 'package:dallel_builder/src/features/book_content/domain/entities/book_chapter.dart';
import 'package:dallel_builder/src/features/book_content/domain/value_objects/page_background.dart';
import 'package:dallel_builder/src/features/book_content/parser/front_matter_parser.dart';
import 'package:dallel_builder/src/features/book_content/parser/markdown_blocks_parser.dart';

class MarkdownChapterParser {
  const MarkdownChapterParser({
    this.frontMatterParser = const FrontMatterParser(),
    this.blocksParser = const MarkdownBlocksParser(),
  });

  final FrontMatterParser frontMatterParser;
  final MarkdownBlocksParser blocksParser;

  BookChapter parse({
    required String id,
    required String sourcePath,
    required String markdown,
  }) {
    final parsed = frontMatterParser.parse(markdown);
    final blocks = blocksParser.parse(parsed.body);
    final firstHeading = blocks.whereType<HeadingBlock>().firstOrNull;

    return BookChapter(
      id: id,
      sourcePath: sourcePath,
      title: parsed.metadata['title'] ?? firstHeading?.text ?? id,
      subtitle: parsed.metadata['subtitle'],
      background: PageBackground(
        color: parsed.metadata['backgroundColor'],
        image: parsed.metadata['backgroundImage'],
      ),
      blocks: blocks,
    );
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
