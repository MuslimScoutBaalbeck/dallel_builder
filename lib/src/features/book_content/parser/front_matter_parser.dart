class ParsedFrontMatter {
  const ParsedFrontMatter({required this.metadata, required this.body});

  final Map<String, String> metadata;
  final String body;
}

class FrontMatterParser {
  const FrontMatterParser();

  ParsedFrontMatter parse(String text) {
    final normalized = text.replaceAll('\r\n', '\n');
    if (!normalized.startsWith('---\n')) {
      return ParsedFrontMatter(metadata: const {}, body: normalized);
    }

    final end = normalized.indexOf('\n---', 4);
    if (end == -1) {
      return ParsedFrontMatter(metadata: const {}, body: normalized);
    }

    final raw = normalized.substring(4, end).trim();
    final bodyStart = normalized.indexOf('\n', end + 4);
    final body = bodyStart == -1 ? '' : normalized.substring(bodyStart + 1);
    final metadata = <String, String>{};

    for (final line in raw.split('\n')) {
      final idx = line.indexOf(':');
      if (idx <= 0) continue;
      final key = line.substring(0, idx).trim();
      var value = line.substring(idx + 1).trim();
      if ((value.startsWith('"') && value.endsWith('"')) ||
          (value.startsWith("'") && value.endsWith("'"))) {
        value = value.substring(1, value.length - 1);
      }
      metadata[key] = value;
    }

    return ParsedFrontMatter(metadata: metadata, body: body);
  }
}
