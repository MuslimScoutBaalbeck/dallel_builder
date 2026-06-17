import 'dart:io';

import 'package:dallel_builder/src/features/book_content/application/book_content_service.dart';
import 'package:dallel_builder/src/features/pdf_rendering/infrastructure/pdf_book_renderer.dart';
import 'package:dallel_builder/src/features/pdf_rendering/presentation/theme/pdf_theme.dart';

class BuildPdfUseCase {
  const BuildPdfUseCase({required this.projectRoot});

  final String projectRoot;

  Future<File> call({String outputPath = 'build/dallel-amanet-elser.pdf'}) async {
    final book = await BookContentService(projectRoot: projectRoot).loadBook();
    final theme = await DallelPdfTheme.load(projectRoot);
    return PdfBookRenderer(projectRoot: projectRoot, theme: theme).render(book, outputPath: outputPath);
  }
}
