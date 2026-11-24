---
name: render-pdf
description: Turn an HTML file into a PDF with the installed Chrome, headless, then check the result (pages, page
  size, fonts, extracted text) and look at every page. Use for résumés, cover letters, reports, invoices or any
  print-ready page, and to check a PDF a build produced or compare two renders. Defers to the project's own
  renderer when it has one.
---

# Render HTML to PDF

The browser is the layout engine: write the page in HTML and CSS, then print it with headless Chrome. The print
call is the easy part. The real work is knowing the PDF is right, and a PDF that exists is not yet a PDF that's
right: check its numbers, then look at it.

## Step 1: use the project's renderer if it has one

Look for one before rendering anything: a build script, a `render.*` file, a Makefile or package-script target. If
the project has one, run it. It carries the project's own settings and checks, and a second renderer beside it
drifts. This skill's checks (Step 4) still apply to what it produces.

## Step 2: put the print settings in the page

Settings that live in the CSS give the same PDF from every renderer: the script here, Playwright, a browser's Print
dialog.

- **Page size and margins:** `@page { size: Letter; margin: 0.5in 0.6in; }`. Without it, headless Chrome prints
  Letter, while a Print dialog uses the machine's default paper, so the same page can come out Letter or A4.
- **Breaks:** `break-before: page` forces one. `break-inside: avoid` keeps a block whole: an entry with its bullets,
  a table row, a figure with its caption.
- **Fonts:** name one that's installed wherever the page is rendered, or one with a metric-compatible fallback
  (Arial falls back to Liberation Sans on Linux, with the same widths, so line breaks hold). A web font fetched by
  URL makes the render depend on the network.
- **Backgrounds** print from headless Chrome. A Print dialog drops them by default unless the element has
  `print-color-adjust: exact`.

## Step 3: render

Run `render.sh` from this skill's directory, with `PREVIEW_DIR` set to a scratch folder:

```bash
PREVIEW_DIR=<scratch>/preview <skill-dir>/render.sh page.html [out.pdf]
```

It prints the PDF's path, pages, page size and fonts (flagging any that aren't embedded), and writes a PNG of each
page. What it handles so you don't have to:

- **Chrome's header and footer:** without `--no-pdf-header-footer`, Chrome stamps the date, the page title, the
  local `file://` path and page numbers on every page. The path leaks the user's directory layout.
- **The user's browser profile:** it renders in a throwaway profile, so a running Chrome is neither touched nor in
  the way.
- **Stale output:** it renders to a temp file and moves it into place only when it's a readable PDF, so a failed
  render never leaves the old PDF looking current.

For a page that JavaScript builds, give it time to finish: add `-- --virtual-time-budget=5000`.

Playwright drives the same engine. In a project that already uses it, `page.pdf(print_background=True,
prefer_css_page_size=True)` with `channel="chrome"` gave a pixel-identical PDF to this script for a static page.
There's no reason to switch either way.

## Step 4: check it, then look at it

1. **Pages and size** match what you meant: a two-page résumé, on Letter. A blank last page means the last block
   overflowed. A page count off by one usually means a margin or font changed.
2. **Fonts** are all embedded, and they're the ones you meant. The names show what Chrome actually used, which
   isn't always what the CSS asked for.
3. **Text** (`pdftotext -layout out.pdf -`), when a machine will read the PDF (an applicant tracking system, a
   search index): it should come out in reading order, with nothing that lives only in an image.
4. **Look at every page:** Read each preview PNG. Look for clipped or overflowing text, a heading stranded at the
   bottom of a page, a stray blank page, a table split badly. This catches what the numbers don't.

## Comparing two renders

Use it for the same file on another machine, or before and after a change. Two PDFs of the same page differ byte
for byte (creation date, document ID), so don't compare the files. Compare the text and the pixels:

```bash
pdftotext -layout a.pdf a.txt; pdftotext -layout b.pdf b.txt; cmp a.txt b.txt
pdftoppm -r 60 -png a.pdf a; pdftoppm -r 60 -png b.pdf b; for f in a-*.png; do cmp "$f" "b${f#a}"; done
```

Same text and same rasters: the same document. Different page count across machines: compare `pdffonts`. A
substituted font is the usual cause.

## Red flags

- A date, a title, a `file://` path or "1/2" in the page margins: the header and footer weren't turned off.
- An A4 page in a Letter document, or the reverse: no `@page size`.
- "It rendered" reported without anyone looking at the pages.
- A second render script added beside the project's own.

## Verification

- [ ] Rendered with the project's renderer, if it has one.
- [ ] Page count and page size are what was intended.
- [ ] Fonts are embedded, and are the intended ones.
- [ ] Every page was looked at.
- [ ] Text extracts in reading order, when a machine will read the PDF.
