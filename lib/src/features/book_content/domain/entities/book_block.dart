sealed class BookBlock {
  const BookBlock();
}

class HeadingBlock extends BookBlock {
  const HeadingBlock({required this.level, required this.text, required this.id});

  final int level;
  final String text;
  final String id;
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
  const ListBlock({required this.items, required this.ordered});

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
