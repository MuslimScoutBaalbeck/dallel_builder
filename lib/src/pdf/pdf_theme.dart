import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class DallelPdfTheme {
  const DallelPdfTheme({
    required this.regular,
    required this.medium,
    required this.bold,
    required this.extraBold,
  });

  final pw.Font regular;
  final pw.Font medium;
  final pw.Font bold;
  final pw.Font extraBold;

  static Future<DallelPdfTheme> load(String rootPath) async {
    final fontsDir = p.join(rootPath, 'assets', 'fonts');

    return DallelPdfTheme(
      regular: await _loadFont(p.join(fontsDir, 'Tajawal-Regular.ttf')),
      medium: await _loadFont(p.join(fontsDir, 'Tajawal-Medium.ttf')),
      bold: await _loadFont(p.join(fontsDir, 'Tajawal-Bold.ttf')),
      extraBold: await _loadFont(p.join(fontsDir, 'Tajawal-ExtraBold.ttf')),
    );
  }

  static Future<pw.Font> _loadFont(String path) async {
    final file = File(path);
    if (!file.existsSync()) {
      throw StateError(
        'Missing font file: $path\n'
            'Put Tajawal font files in assets/fonts before running the builder.',
      );
    }

    final bytes = await file.readAsBytes();
    return pw.Font.ttf(
      ByteData.view(bytes.buffer, bytes.offsetInBytes, bytes.lengthInBytes),
    );
  }

  // Requested colors
  PdfColor get pageBackground => PdfColor.fromHex('#f6f2e8');
  PdfColor get green => PdfColor.fromHex('#33593f');
  PdfColor get text => PdfColor.fromHex('#272727');

  // Supporting colors
  PdfColor get lightGreen => PdfColor.fromHex('#dfe8dc');
  PdfColor get softGreen => PdfColor.fromHex('#e9efe6');
  PdfColor get cream => PdfColor.fromHex('#f6f2e8');
  PdfColor get muted => PdfColor.fromHex('#777777');
  PdfColor get border => PdfColor.fromHex('#33593f');

  // Body
  pw.TextStyle get body => pw.TextStyle(
    font: medium,
    fontSize: 16,
    height: 1.55,
    color: text,
  );

  pw.TextStyle get bodyBold => pw.TextStyle(
    font: bold,
    fontSize: 16,
    height: 1.5,
    color: text,
  );

  // Headings
  pw.TextStyle get h1 => pw.TextStyle(
    font: bold,
    fontSize: 90,
    height: 1.05,
    color: green,
  );

  pw.TextStyle get h2 => pw.TextStyle(
    font: bold,
    fontSize: 20,
    height: 1.3,
    color: green,
  );

  pw.TextStyle get h3 => pw.TextStyle(
    font: bold,
    fontSize: 18,
    height: 1.35,
    color: green,
  );

  // Footer page number
  pw.TextStyle get pageWord => pw.TextStyle(
    font: bold,
    fontSize: 10,
    color: green,
  );

  pw.TextStyle get pageNumber => pw.TextStyle(
    font: bold,
    fontSize: 10,
    color: text,
  );

  pw.TextStyle get small => pw.TextStyle(
    font: regular,
    fontSize: 9.5,
    color: muted,
  );
}
