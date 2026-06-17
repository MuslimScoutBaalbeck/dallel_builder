import 'package:dallel_builder/src/features/book_content/domain/entities/book_chapter.dart';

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
