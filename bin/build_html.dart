import 'dart:io';

import 'package:args/args.dart';
import 'package:dallel_builder/src/html/html_renderer.dart';
import 'package:dallel_builder/src/parser/markdown_book_parser.dart';

Future<void> main(List<String> args) async {
  final parser = ArgParser()
    ..addOption('root', abbr: 'r', defaultsTo: Directory.current.path, help: 'Project root path')
    ..addOption('out', abbr: 'o', defaultsTo: 'build/html/index.html', help: 'Output HTML path relative to root');

  final result = parser.parse(args);
  final root = result['root'] as String;
  final out = result['out'] as String;

  final book = await MarkdownBookParser(root).load();
  final file = await DallelHtmlRenderer(root).render(book, outputPath: out);
  stdout.writeln('HTML created: ${file.path}');
}
