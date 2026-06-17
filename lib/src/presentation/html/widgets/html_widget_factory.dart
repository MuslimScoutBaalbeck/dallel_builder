import 'package:dallel_builder/src/domain/entities/book_block.dart';
import 'package:dallel_builder/src/infrastructure/html/html_escape.dart';

class HtmlWidgetFactory {
  const HtmlWidgetFactory();

  String build(BookBlock block) {
    return switch (block) {
      HeadingBlock() => _heading(block),
      ParagraphBlock() => '<p>${htmlEscape(block.text)}</p>',
      QuoteBlock() => '<blockquote>${htmlEscape(block.text)}</blockquote>',
      ListBlock() => _list(block),
      ImageBlock() => _image(block),
      CalloutBlock() => _callout(block),
      PageBreakBlock() => '<div class="page-break"></div>',
    };
  }

  String _heading(HeadingBlock block) {
    final level = block.level.clamp(1, 6);
    final id = block.id == null ? '' : ' id="${htmlEscape(block.id!)}"';
    return '<h$level$id>${htmlEscape(block.text)}</h$level>';
  }

  String _list(ListBlock block) {
    final tag = block.ordered ? 'ol' : 'ul';
    final items = block.items.map((e) => '<li>${htmlEscape(e)}</li>').join('\n');
    return '<$tag>$items</$tag>';
  }

  String _image(ImageBlock block) {
    return '<figure><img src="${htmlEscape(block.path)}" alt="${htmlEscape(block.alt)}"><figcaption>${htmlEscape(block.alt)}</figcaption></figure>';
  }

  String _callout(CalloutBlock block) {
    final title = switch (block.kind) {
      'warning' => 'تنبيه',
      'rule' => 'قاعدة عملية',
      'important' => 'مهم',
      _ => 'ملاحظة',
    };
    return '<aside class="callout callout-${htmlEscape(block.kind)}"><strong>${htmlEscape(title)}</strong><p>${htmlEscape(block.text)}</p></aside>';
  }
}
