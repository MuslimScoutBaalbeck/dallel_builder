import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:pdf/widgets.dart' as pw;

class DallelPdfFonts {
  const DallelPdfFonts({
    required this.regular,
    required this.medium,
    required this.bold,
    required this.extraBold,
  });

  final pw.Font regular;
  final pw.Font medium;
  final pw.Font bold;
  final pw.Font extraBold;

  static Future<DallelPdfFonts> load(String rootPath) async {
    final dir = p.join(rootPath, 'assets', 'fonts');
    return DallelPdfFonts(
      regular: await _font(p.join(dir, 'Tajawal-Regular.ttf')),
      medium: await _font(p.join(dir, 'Tajawal-Medium.ttf')),
      bold: await _font(p.join(dir, 'Tajawal-Bold.ttf')),
      extraBold: await _font(p.join(dir, 'Tajawal-ExtraBold.ttf')),
    );
  }

  static Future<pw.Font> _font(String path) async {
    final file = File(path);
    if (!file.existsSync()) {
      throw StateError('Missing font: $path');
    }
    final bytes = await file.readAsBytes();
    return pw.Font.ttf(ByteData.view(bytes.buffer, bytes.offsetInBytes, bytes.lengthInBytes));
  }
}
