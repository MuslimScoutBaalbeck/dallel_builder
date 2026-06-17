import 'dart:convert';
import 'dart:io';

import 'package:dallel_builder/src/domain/entities/book_project.dart';
import 'package:dallel_builder/src/infrastructure/content/markdown_book_parser.dart';
import 'package:path/path.dart' as p;

class BookLoader {
  const BookLoader({required this.projectRoot});

  final String projectRoot;

  Future<BookProject> load() async {
    final manifestFile = File(p.join(projectRoot, 'content', 'book.json'));
    if (!manifestFile.existsSync()) {
      throw StateError('Missing content/book.json');
    }

    final manifest = jsonDecode(await manifestFile.readAsString()) as Map<String, dynamic>;
    final parser = MarkdownBookParser();
    final items = manifest['chapters'] as List<dynamic>? ?? const [];
    final chapters = <dynamic>[];

    for (final item in items) {
      final map = item as Map<String, dynamic>;
      final sourcePath = map['path'] as String;
      final id = map['id'] as String? ?? p.basenameWithoutExtension(sourcePath);
      final file = File(p.join(projectRoot, sourcePath));
      if (!file.existsSync()) throw StateError('Missing content file: $sourcePath');
      chapters.add(parser.parseChapter(
        id: id,
        sourcePath: sourcePath,
        markdown: await file.readAsString(),
      ));
    }

    return BookProject(
      title: manifest['title'] as String? ?? 'دليل أمانة السر الكشفية',
      subtitle: manifest['subtitle'] as String? ?? '',
      author: manifest['author'] as String? ?? '',
      coverImage: manifest['coverImage'] as String? ?? 'assets/images/cover.png',
      chapters: chapters.cast(),
    );
  }
}
