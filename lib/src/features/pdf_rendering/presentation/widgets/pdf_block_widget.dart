import 'package:pdf/widgets.dart' as pw;

abstract interface class PdfBlockWidget<T> {
  pw.Widget build(T block);
}
