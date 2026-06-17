import 'package:dallel_builder/src/features/book_content/data/book_manifest_loader.dart';
import 'package:dallel_builder/src/features/book_content/domain/entities/book_project.dart';

class BookContentService {
  const BookContentService({required this.projectRoot});

  final String projectRoot;

  Future<BookProject> loadBook() => BookManifestLoader(projectRoot: projectRoot).load();
}
