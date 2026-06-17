import 'package:dallel_builder/src/features/pdf_rendering/presentation/theme/pdf_colors.dart';
import 'package:dallel_builder/src/features/pdf_rendering/presentation/theme/pdf_fonts.dart';
import 'package:pdf/widgets.dart' as pw;

class DallelPdfTheme {
  const DallelPdfTheme({required this.fonts, this.colors = const DallelPdfColors()});

  final DallelPdfFonts fonts;
  final DallelPdfColors colors;

  static Future<DallelPdfTheme> load(String rootPath) async {
    return DallelPdfTheme(fonts: await DallelPdfFonts.load(rootPath));
  }

  pw.TextStyle get body => pw.TextStyle(font: fonts.medium, fontSize: 16, height: 1.55, color: colors.text);
  pw.TextStyle get bodyBold => pw.TextStyle(font: fonts.bold, fontSize: 16, height: 1.5, color: colors.text);
  pw.TextStyle get h1 => pw.TextStyle(font: fonts.bold, fontSize: 90, height: 1.05, color: colors.green);
  pw.TextStyle get h2 => pw.TextStyle(font: fonts.bold, fontSize: 20, height: 1.3, color: colors.green);
  pw.TextStyle get h3 => pw.TextStyle(font: fonts.bold, fontSize: 18, height: 1.35, color: colors.green);
  pw.TextStyle get small => pw.TextStyle(font: fonts.regular, fontSize: 9.5, color: colors.muted);
  pw.TextStyle get pageWord => pw.TextStyle(font: fonts.bold, fontSize: 10, color: colors.green);
  pw.TextStyle get pageNumber => pw.TextStyle(font: fonts.bold, fontSize: 10, color: colors.text);
}
