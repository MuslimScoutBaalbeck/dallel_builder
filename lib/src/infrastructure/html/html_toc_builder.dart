import 'package:dallel_builder/src/domain/entities/book_block.dart';
import 'package:dallel_builder/src/domain/entities/book_project.dart';
import 'package:dallel_builder/src/domain/entities/table_of_contents.dart';
import 'package:dallel_builder/src/shared/slug.dart';

class HtmlTocBuilder {
  const HtmlTocBuilder();

  List<TocItem> build(BookProject book) {
    final items = <TocItem>[];
    for (final chapter in book.chapters.where((c) => !c.id.startsWith('00-cover'))) {
      final children = <TocItem>[];
      for (final block in chapter.blocks) {
        if (block is HeadingBlock && block.level == 2) {
          children.add(TocItem(title: block.text, level: 2, anchor: block.id ?? slugify(block.text)));
        }
      }
      items.add(TocItem(title: chapter.title, level: 1, anchor: chapter.id, children: children));
    }
    return items;
  }
}
