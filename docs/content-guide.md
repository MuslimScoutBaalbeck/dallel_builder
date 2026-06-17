# Content Guide

All content is stored in `content/` as Markdown files.

## Add a chapter

1. Create a file such as:

```text
content/16-new-chapter.md
```

2. Add it to `content/book.json`:

```json
{"id": "16-new-chapter", "path": "content/16-new-chapter.md"}
```

## Front matter

Each chapter can define metadata:

```markdown
---
title: الباب الأول — مدخل إلى أمانة السر الكشفية
backgroundColor: "#f6f2e8"
backgroundImage: "assets/images/chapter-01.png"
---
```

`backgroundColor` and `backgroundImage` are used by the HTML renderer. PDF chapter divider colors are controlled from code.

## Headings

```markdown
# Level 1: chapter title
## Level 2: included in table of contents
### Level 3: section inside page, not included in main TOC
```

The table of contents uses two levels only: `#` and `##`.

## Page break

Use this marker to force a PDF and HTML page break:

```markdown
---page---
```
