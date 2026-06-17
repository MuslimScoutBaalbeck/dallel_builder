import 'dart:io';

import 'package:dallel_builder/src/infrastructure/content/book_loader.dart';
import 'package:dallel_builder/src/infrastructure/html/html_book_renderer.dart';
import 'package:dallel_builder/src/infrastructure/pdf/pdf_book_renderer.dart';
import 'package:dallel_builder/src/presentation/pdf/pdf_theme.dart';

class BookBuildService {
  const BookBuildService({required this.projectRoot});

  final String projectRoot;

  Future<File> buildPdf({String outputPath = 'build/dallel-amanet-elser.pdf'}) async {
    final loader = BookLoader(projectRoot: projectRoot);
    final book = await loader.load();
    final theme = await DallelPdfTheme.load(projectRoot);
    final renderer = PdfBookRenderer(projectRoot: projectRoot, theme: theme);
    return renderer.render(book, outputPath: outputPath);
  }

  Future<Directory> buildHtml({
    String outputDir = 'build/web',
    String? releaseVersion,
  }) async {
    final loader = BookLoader(projectRoot: projectRoot);
    final book = await loader.load();
    final renderer = HtmlBookRenderer(projectRoot: projectRoot);
    return renderer.render(
      book,
      outputDir: outputDir,
      releaseVersion: releaseVersion,
    );
  }
}
