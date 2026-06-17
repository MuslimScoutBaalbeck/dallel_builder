import 'dart:io';

import 'package:dallel_builder/src/features/book_content/application/book_content_service.dart';
import 'package:dallel_builder/src/features/html_rendering/infrastructure/html_book_renderer.dart';

class BuildHtmlUseCase {
  const BuildHtmlUseCase({required this.projectRoot});

  final String projectRoot;

  Future<Directory> call({String outputDir = 'build/web', String? releaseVersion}) async {
    final book = await BookContentService(projectRoot: projectRoot).loadBook();
    return HtmlBookRenderer(projectRoot: projectRoot).render(book, outputDir: outputDir, releaseVersion: releaseVersion);
  }
}
