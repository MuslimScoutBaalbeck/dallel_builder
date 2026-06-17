get:
	fvm dart pub get

analyze:
	fvm dart analyze

test:
	fvm dart test

pdf:
	fvm dart run bin/build_pdf.dart

html:
	fvm dart run bin/build_html.dart

build:
	fvm dart run bin/build_pdf.dart
	fvm dart run bin/build_html.dart

preview-html:
	watchexec --watch content --watch lib --watch assets --exts md,dart,json,css,html,png,jpg,jpeg --clear=clear -- fvm dart run bin/build_html.dart

preview-pdf:
	watchexec --watch content --watch lib --watch assets --exts md,dart,json,ttf,png,jpg,jpeg --clear=clear -- fvm dart run bin/build_pdf.dart
