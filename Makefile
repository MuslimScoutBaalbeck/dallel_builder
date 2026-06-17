pdf:
	fvm dart run bin/build_pdf.dart

preview-html:
	watchexec --watch content --watch lib --watch assets --watch styles --exts md,dart,json,css,html,png,jpg,jpeg --clear=clear -- fvm dart run bin/build_html.dart

preview-pdf:
	watchexec --watch content --watch lib --watch assets --exts md,dart,json,ttf,png,jpg,jpeg --clear=clear -- fvm dart run bin/build_pdf.dart
html:
	fvm dart run bin/build_html.dart
