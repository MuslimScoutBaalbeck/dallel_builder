class PageBackground {
  const PageBackground({this.color, this.image});

  final String? color;
  final String? image;

  bool get isEmpty => (color == null || color!.trim().isEmpty) && (image == null || image!.trim().isEmpty);
}
