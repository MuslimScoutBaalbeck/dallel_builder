# Release Process

The workflow is manual and uses GitHub Actions.

1. Push content/code changes to `main`.
2. Open GitHub Actions.
3. Run `Build Release and Publish Pages`.
4. Enter a version such as `v1.0.0`.
5. The workflow builds PDF and HTML.
6. It creates or updates the GitHub Release.
7. It uploads PDF and HTML ZIP as release assets.
8. It deploys the HTML site to GitHub Pages.

The HTML build accepts:

```bash
dart run bin/build_html.dart --release-version v1.0.0
```

This injects a PDF download link pointing to the release asset.
