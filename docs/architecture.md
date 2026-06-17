# Architecture

This project uses a feature-first clean architecture style.

```text
lib/src/
  core/
    html/
    release/
    utils/
  features/
    book_content/
      domain/
      parser/
      data/
      application/
    pdf_rendering/
      application/
      infrastructure/
      presentation/
    html_rendering/
      application/
      infrastructure/
      presentation/
```

## Dependency direction

- `domain` contains entities only.
- `parser` converts Markdown into domain blocks.
- `data` loads files and creates a `BookProject`.
- `application` exposes use cases.
- `infrastructure` writes PDF/HTML files.
- `presentation` contains widgets, styles, and visual decisions.

## Why feature-first?

The project has two output features: PDF rendering and HTML rendering. Keeping each feature in its own folder makes it easier to change PDF design without touching HTML design, and easier to add a new output later.
