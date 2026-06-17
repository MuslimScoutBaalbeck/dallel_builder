class ReleaseLinks {
  const ReleaseLinks({required this.repository, this.version});

  final String repository;
  final String? version;

  bool get hasRelease => version != null && version!.trim().isNotEmpty;

  String? get pdfUrl {
    if (!hasRelease) return null;
    return 'https://github.com/$repository/releases/download/$version/dallel-amanet-elser-$version.pdf';
  }

  String? get htmlZipUrl {
    if (!hasRelease) return null;
    return 'https://github.com/$repository/releases/download/$version/dallel-amanet-elser-html-$version.zip';
  }

  Map<String, String?> toJson() => {
        'version': version,
        'pdf': pdfUrl,
        'htmlZip': htmlZipUrl,
      };
}
