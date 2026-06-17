import 'dart:io';

import 'package:dallel_builder/dallel_builder.dart';

Future<void> main(List<String> args) async {
  final root = Directory.current.path;
  final output = _readOption(args, '--output') ?? 'build/dallel-amanet-elser.pdf';
  final file = await BuildPdfUseCase(projectRoot: root).call(outputPath: output);
  stdout.writeln('PDF generated: ${file.path}');
}

String? _readOption(List<String> args, String name) {
  final index = args.indexOf(name);
  if (index == -1 || index + 1 >= args.length) return null;
  return args[index + 1];
}
