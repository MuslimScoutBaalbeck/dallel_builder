import 'package:dallel_builder/src/core/html/html_escape.dart';
import 'package:dallel_builder/src/features/book_content/domain/entities/book_block.dart';

class HtmlWidgetFactory {
  const HtmlWidgetFactory();

  String build(BookBlock block) {
    return switch (block) {
      HeadingBlock(level: 1) => '<h1 id="${htmlEscape(block.id)}">${htmlEscape(block.text)}</h1>',
      HeadingBlock(level: 2) => '<h2 id="${htmlEscape(block.id)}">${htmlEscape(block.text)}</h2>',
      HeadingBlock(level: 3) => '<h3 id="${htmlEscape(block.id)}">${htmlEscape(block.text)}</h3>',
      HeadingBlock() => '<h4 id="${htmlEscape(block.id)}">${htmlEscape(block.text)}</h4>',
      ParagraphBlock() => '<p>${htmlEscape(block.text)}</p>',
      QuoteBlock() => '<blockquote>${htmlEscape(block.text)}</blockquote>',
      ListBlock() => _list(block),
      ImageBlock() => _image(block),
      CalloutBlock() => _callout(block),
      PageBreakBlock() => '<div class="page-break" aria-label="فاصل صفحة"></div>',
    };
  }

  String _list(ListBlock block) {
    final tag = block.ordered ? 'ol' : 'ul';
    final items = block.items.map((item) => '<li>${htmlEscape(item)}</li>').join();
    return '<$tag>$items</$tag>';
  }

  String _image(ImageBlock block) {
    return '<figure><img src="../${htmlEscape(block.path)}" alt="${htmlEscape(block.alt)}"><figcaption>${htmlEscape(block.alt)}</figcaption></figure>';
  }

  String _callout(CalloutBlock block) {
    final label = switch (block.kind) {
      'warning' => 'تنبيه',
      'rule' => 'قاعدة عملية',
      'important' => 'مهم',
      _ => 'ملاحظة',
    };
    return '<aside class="callout callout-${htmlEscape(block.kind)}"><strong>$label</strong><p>${htmlEscape(block.text)}</p></aside>';
  }
}
