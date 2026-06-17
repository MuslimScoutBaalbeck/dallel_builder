import 'dart:convert';
import 'dart:io';

import 'package:dallel_builder/src/features/book_content/domain/entities/book_project.dart';
import 'package:dallel_builder/src/features/book_content/parser/markdown_chapter_parser.dart';
import 'package:path/path.dart' as p;

class BookManifestLoader {
  const BookManifestLoader({required this.projectRoot, this.parser = const MarkdownChapterParser()});

  final String projectRoot;
  final MarkdownChapterParser parser;

  Future<BookProject> load() async {
    final manifestFile = File(p.join(projectRoot, 'content', 'book.json'));
    if (!manifestFile.existsSync()) {
      throw StateError('Missing content/book.json');
    }

    final manifest = jsonDecode(await manifestFile.readAsString()) as Map<String, dynamic>;
    final chapters = <dynamic>[];
    for (final item in (manifest['chapters'] as List<dynamic>? ?? const <dynamic>[])) {
      final map = item as Map<String, dynamic>;
      final sourcePath = map['path'] as String;
      final id = map['id'] as String? ?? p.basenameWithoutExtension(sourcePath);
      final file = File(p.join(projectRoot, sourcePath));
      if (!file.existsSync()) throw StateError('Missing content file: $sourcePath');
      chapters.add(parser.parse(id: id, sourcePath: sourcePath, markdown: await file.readAsString()));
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
