# Dallel Builder

Dart CLI builder for **دليل أمانة السر الكشفية**.

Outputs:

- Custom PDF using Dart `pdf` widgets.
- Multi-page HTML website.

## Install

```bash
fvm dart pub get
```

Put Tajawal font files in:

```text
assets/fonts/
```

Required:

```text
Tajawal-Regular.ttf
Tajawal-Medium.ttf
Tajawal-Bold.ttf
Tajawal-ExtraBold.ttf
```

## Build PDF

```bash
fvm dart run bin/build_pdf.dart
```

Output:

```text
build/dallel-amanet-elser.pdf
```

## Build HTML

```bash
fvm dart run bin/build_html.dart
```

Output:

```text
build/web/index.html
build/web/pages/*.html
```

## Build HTML with release link

```bash
fvm dart run bin/build_html.dart --release-version v1.0.0
```

## Architecture

See:

- `docs/architecture.md`
- `docs/content-guide.md`
- `docs/markdown-syntax.md`
- `docs/release-process.md`
