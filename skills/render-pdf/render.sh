#!/usr/bin/env bash
# Render an HTML file to PDF with the installed Chrome, headless, then report what came out: pages, page size and
# fonts, plus a PNG of every page to look at.
#
#   render.sh <in.html> [<out.pdf>] [-- <extra Chrome flags>]
#
#   out.pdf      defaults to the input's name with .pdf, beside it
#   PREVIEW_DIR  if set, a PNG of each page is written there (page-1.png, ...; zero-padded past 9 pages),
#                replacing the page-*.png a previous run left
#   CHROME       the browser to use; defaults to the first of google-chrome, chromium, chromium-browser on PATH
#
# Needs Chrome or Chromium, and poppler-utils (pdfinfo, pdffonts, pdftoppm).
# Uses a throwaway browser profile, never the user's, and turns off the header and footer Chrome otherwise stamps
# on every page (date, title, local file path, page numbers). Renders to a temp file and moves it into place only
# when it is a readable PDF, so a failed render never leaves an old PDF that looks new.
set -euo pipefail

[ $# -ge 1 ] || { awk 'NR > 1 && !/^#/ { exit } NR > 1' "$0" >&2; exit 2; }
in=$(realpath "$1"); shift
out="${in%.*}.pdf"
if [ $# -gt 0 ] && [ "$1" != "--" ]; then out=$(realpath -m "$1"); shift; fi
[ "${1:-}" = "--" ] && shift
extra=("$@")

[ -f "$in" ] || { echo "No such file: $in" >&2; exit 2; }
chrome=${CHROME:-$(command -v google-chrome || command -v chromium || command -v chromium-browser || true)}
[ -n "$chrome" ] || { echo "No Chrome or Chromium on PATH (set CHROME)" >&2; exit 2; }
for t in pdfinfo pdffonts pdftoppm; do
  command -v "$t" > /dev/null || { echo "$t not found: install poppler-utils" >&2; exit 2; }
done

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
timeout 120 "$chrome" --headless --disable-gpu --no-first-run --no-default-browser-check \
  --user-data-dir="$tmp/profile" --no-pdf-header-footer --print-to-pdf="$tmp/out.pdf" \
  "${extra[@]}" "file://$in" > "$tmp/chrome.log" 2>&1 || true
if ! pdfinfo "$tmp/out.pdf" > "$tmp/info" 2> /dev/null; then
  echo "Render failed; $out was not touched. Chrome said:" >&2
  tail -5 "$tmp/chrome.log" >&2
  exit 1
fi
mkdir -p "$(dirname "$out")"
mv "$tmp/out.pdf" "$out"

echo "$out"
grep -E '^(Pages|Page size):' "$tmp/info" | sed 's/  */ /g'
echo "Fonts:"
pdffonts "$out" | tail -n +3 | awk '{ emb = $(NF-4); printf "  %s%s\n", $1, (emb == "yes" ? "" : "   NOT EMBEDDED") }' | sort -u
if [ -n "${PREVIEW_DIR:-}" ]; then
  mkdir -p "$PREVIEW_DIR"
  rm -f "$PREVIEW_DIR"/page-*.png
  pdftoppm -r 60 -png "$out" "$PREVIEW_DIR/page"
  echo "Previews:"
  ls -1 "$PREVIEW_DIR"/page-*.png | sed 's/^/  /'
fi
