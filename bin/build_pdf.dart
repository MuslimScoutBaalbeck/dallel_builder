import 'dart:io';

import 'package:args/args.dart';
import 'package:dallel_builder/src/parser/markdown_book_parser.dart';
import 'package:dallel_builder/src/pdf/pdf_renderer.dart';
import 'package:dallel_builder/src/pdf/pdf_theme.dart';


Future<void> main(List<String> args) async {
  final parser = ArgParser()
    ..addOption('root', abbr: 'r', defaultsTo: Directory.current.path, help: 'Project root path')
    ..addOption('out', abbr: 'o', defaultsTo: 'build/dallel-amanet-elser.pdf', help: 'Output PDF path relative to root');

  final result = parser.parse(args);
  final root = result['root'] as String;
  final out = result['out'] as String;

  final book = await MarkdownBookParser(root).load();
  final theme = await DallelPdfTheme.load(root);
  final file = await DallelPdfRenderer(projectRoot: root, theme: theme).render(book, outputPath: out);
  stdout.writeln('PDF created: ${file.path}');
}
