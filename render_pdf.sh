#!/usr/bin/env bash
set -euo pipefail
dart pub get
dart run bin/build_pdf.dart
