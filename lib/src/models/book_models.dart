sealed class BookBlock {
  const BookBlock();
}

class HeadingBlock extends BookBlock {
  const HeadingBlock(this.level, this.text);
  final int level;
  final String text;
}

class ParagraphBlock extends BookBlock {
  const ParagraphBlock(this.text);
  final String text;
}

class QuoteBlock extends BookBlock {
  const QuoteBlock(this.text);
  final String text;
}

class ListBlock extends BookBlock {
  const ListBlock(this.items, {this.ordered = false});
  final List<String> items;
  final bool ordered;
}

class ImageBlock extends BookBlock {
  const ImageBlock({required this.path, required this.alt});
  final String path;
  final String alt;
}

class CalloutBlock extends BookBlock {
  const CalloutBlock({required this.kind, required this.text});
  final String kind;
  final String text;
}

class PageBreakBlock extends BookBlock {
  const PageBreakBlock();
}

class BookChapter {

  const BookChapter({
    required this.id,
    required this.title,
    required this.sourcePath,
    required this.blocks,
  });
  final String id;
  final String title;
  final String sourcePath;
  final List<BookBlock> blocks;
}

class BookProject {

  const BookProject({
    required this.title,
    required this.subtitle,
    required this.author,
    required this.coverImage,
    required this.chapters,
  });
  final String title;
  final String subtitle;
  final String author;
  final String coverImage;
  final List<BookChapter> chapters;
}
