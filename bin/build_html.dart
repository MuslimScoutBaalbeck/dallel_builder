import 'dart:io';

import 'package:dallel_builder/dallel_builder.dart';

Future<void> main(List<String> args) async {
  final root = Directory.current.path;
  final output = _readOption(args, '--output') ?? 'build/web';
  final releaseVersion = _readOption(args, '--release-version');
  final dir = await BuildHtmlUseCase(projectRoot: root).call(outputDir: output, releaseVersion: releaseVersion);
  stdout.writeln('HTML generated: ${dir.path}');
}

String? _readOption(List<String> args, String name) {
  final index = args.indexOf(name);
  if (index == -1 || index + 1 >= args.length) return null;
  return args[index + 1];
}
