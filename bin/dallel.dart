import 'dart:io';

import 'package:dallel_builder/dallel_builder.dart';

Future<void> main(List<String> args) async {
  final root = Directory.current.path;
  if (args.contains('pdf')) {
    final file = await BuildPdfUseCase(projectRoot: root).call();
    stdout.writeln('PDF generated: ${file.path}');
    return;
  }
  if (args.contains('html')) {
    final dir = await BuildHtmlUseCase(projectRoot: root).call();
    stdout.writeln('HTML generated: ${dir.path}');
    return;
  }
  if (args.contains('all')) {
    final file = await BuildPdfUseCase(projectRoot: root).call();
    final dir = await BuildHtmlUseCase(projectRoot: root).call();
    stdout..writeln('PDF generated: ${file.path}')
    ..writeln('HTML generated: ${dir.path}');
    return;
  }
  stdout.writeln('Usage: dart run bin/dallel.dart [pdf|html|all]');
}
