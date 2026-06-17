import 'package:dallel_builder/src/features/book_content/domain/entities/book_block.dart';
import 'package:dallel_builder/src/features/book_content/domain/value_objects/page_background.dart';

class BookChapter {
  const BookChapter({
    required this.id,
    required this.title,
    required this.sourcePath,
    required this.blocks,
    this.subtitle,
    this.background = const PageBackground(),
  });

  final String id;
  final String title;
  final String sourcePath;
  final List<BookBlock> blocks;
  final String? subtitle;
  final PageBackground background;

  String? get backgroundColor => background.color;
  String? get backgroundImage => background.image;
}
