String slugify(String input) {
  final cleaned = input
      .trim()
      .replaceAll(RegExp(r'[\u064B-\u065F]'), '')
      .replaceAll(RegExp(r'[^\u0600-\u06FFa-zA-Z0-9]+'), '-')
      .replaceAll(RegExp('-+'), '-')
      .replaceAll(RegExp(r'^-|-$'), '');
  return cleaned.isEmpty ? 'section' : cleaned.toLowerCase();
}
