import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:pdf/widgets.dart' as pw;

class DallelPdfFonts {
  const DallelPdfFonts({required this.regular, required this.medium, required this.bold, required this.extraBold});

  final pw.Font regular;
  final pw.Font medium;
  final pw.Font bold;
  final pw.Font extraBold;

  static Future<DallelPdfFonts> load(String rootPath) async {
    final fontsDir = p.join(rootPath, 'assets', 'fonts');
    return DallelPdfFonts(
      regular: await _loadFont(p.join(fontsDir, 'Tajawal-Regular.ttf')),
      medium: await _loadFont(p.join(fontsDir, 'Tajawal-Medium.ttf')),
      bold: await _loadFont(p.join(fontsDir, 'Tajawal-Bold.ttf')),
      extraBold: await _loadFont(p.join(fontsDir, 'Tajawal-ExtraBold.ttf')),
    );
  }

  static Future<pw.Font> _loadFont(String path) async {
    final file = File(path);
    if (!file.existsSync()) {
      throw StateError('Missing font file: $path\nPut Tajawal font files in assets/fonts.');
    }
    final bytes = await file.readAsBytes();
    return pw.Font.ttf(ByteData.view(bytes.buffer, bytes.offsetInBytes, bytes.lengthInBytes));
  }
}
