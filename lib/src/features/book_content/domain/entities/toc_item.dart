class TocItem {
  const TocItem({
    required this.title,
    required this.level,
    required this.anchor,
    this.children = const [],
    this.pageNumber,
  });

  final String title;
  final int level;
  final String anchor;
  final List<TocItem> children;
  final int? pageNumber;
}
