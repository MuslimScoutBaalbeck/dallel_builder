import 'package:dallel_builder/src/features/book_content/domain/entities/book_block.dart';
import 'package:dallel_builder/src/features/book_content/domain/entities/book_project.dart';
import 'package:dallel_builder/src/features/book_content/domain/entities/toc_item.dart';

class HtmlTocBuilder {
  const HtmlTocBuilder();

  List<TocItem> build(BookProject book) {
    final items = <TocItem>[];
    for (final chapter in book.chapters.where((c) => !c.id.startsWith('00-cover'))) {
      final children = chapter.blocks
          .whereType<HeadingBlock>()
          .where((h) => h.level == 2)
          .map((h) => TocItem(title: h.text, level: 2, anchor: h.id))
          .toList();
      items.add(TocItem(title: chapter.title, level: 1, anchor: chapter.id, children: children));
    }
    return items;
  }
}
