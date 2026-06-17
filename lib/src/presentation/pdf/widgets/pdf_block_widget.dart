import 'package:dallel_builder/src/domain/entities/book_block.dart';
import 'package:pdf/widgets.dart' as pw;

abstract interface class PdfBlockWidget<T extends BookBlock> {
  pw.Widget build(T block);
}
