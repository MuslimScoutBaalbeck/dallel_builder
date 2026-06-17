import 'package:dallel_builder/src/domain/entities/book_block.dart';

class BookChapter {
  const BookChapter({
    required this.id,
    required this.title,
    required this.sourcePath,
    required this.blocks,
    this.subtitle,
    this.backgroundColor,
    this.backgroundImage,
  });

  final String id;
  final String title;
  final String sourcePath;
  final List<BookBlock> blocks;
  final String? subtitle;
  final String? backgroundColor;
  final String? backgroundImage;
}
