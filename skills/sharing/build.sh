#!/usr/bin/env bash
# Build a technical document into a PDF.
#   build.sh <doc-dir> [out.pdf]
# <doc-dir> holds index.html and, optionally, diagrams/*.mmd. Each diagram is rendered to
# diagrams/<name>.svg next to its source, then Chromium prints index.html to the PDF, and a
# self-contained copy of index.html (diagrams and local images inlined as data URIs) is written beside the PDF
# as <out>.html, so it opens on its own and in claude-shell's sandboxed viewer.
# Default output: <home-repo>/tmp/docs/<doc-dir name>.pdf
set -euo pipefail

MERMAID_IMAGE=minlag/mermaid-cli:11.4.2
CHROME_IMAGE=zenika/alpine-chrome:124

dir=$(cd "${1:?usage: build.sh <doc-dir> [out.pdf]}" && pwd)
[[ -f "$dir/index.html" ]] || { echo "no index.html in $dir" >&2; exit 1; }
home_repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
out=${2:-$home_repo/tmp/docs/$(basename "$dir").pdf}
mkdir -p "$(dirname "$out")"
out=$(cd "$(dirname "$out")" && pwd)/$(basename "$out")

# Render only the diagrams whose .svg is missing or older than its .mmd, all in one container.
shopt -s nullglob
stale=()
for src in "$dir"/diagrams/*.mmd; do
  svg=${src%.mmd}.svg
  [[ -f "$svg" && "$svg" -nt "$src" ]] || stale+=("$(basename "$src")")
done
if ((${#stale[@]})); then
  docker run --rm -u "$(id -u):$(id -g)" -v "$dir/diagrams:/data" --entrypoint sh "$MERMAID_IMAGE" \
    -c 'for f in "$@"; do
          /home/mermaidcli/node_modules/.bin/mmdc -p /puppeteer-config.json -q -t neutral \
            -b transparent -i "/data/$f" -o "/data/${f%.mmd}.svg" && echo "diagram  ${f%.mmd}.svg"
        done' sh "${stale[@]}"
fi

# Chromium prints nothing, and still exits 0, when --virtual-time-budget meets a page with
# large images (screenshots): print again without it, and fail if there is still no PDF.
print_pdf() {
  docker run --rm -u "$(id -u):$(id -g)" \
    -v "$dir:/work:ro" -v "$(dirname "$out"):/out" "$CHROME_IMAGE" \
    --no-sandbox --headless --disable-gpu --no-pdf-header-footer \
    --run-all-compositor-stages-before-draw "$@" \
    --print-to-pdf="/out/$(basename "$out")" file:///work/index.html 2>/dev/null
}
rm -f "$out"
print_pdf --virtual-time-budget=5000
[[ -s "$out" ]] || print_pdf
[[ -s "$out" ]] || { echo "Chromium wrote no PDF for $dir/index.html" >&2; exit 1; }

html=${out%.pdf}.html
python3 -I - "$dir" "$html" <<'PY'
import base64, pathlib, re, sys
src, dst = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
def inline(m):
    f = src / m.group(2)
    if not f.is_file():
        return m.group(0)
    mime = {"svg": "image/svg+xml", "png": "image/png", "jpg": "image/jpeg",
            "jpeg": "image/jpeg", "webp": "image/webp"}[f.suffix[1:].lower()]
    data = base64.b64encode(f.read_bytes()).decode()
    return f'{m.group(1)}data:{mime};base64,{data}{m.group(3)}'
page = (src / "index.html").read_text(encoding="utf-8")
local_img = r'(src=")([\w./-]+\.(?:svg|png|jpe?g|webp))(")'
dst.write_text(re.sub(local_img, inline, page, flags=re.I), encoding="utf-8")
PY

echo "pdf      $out"
echo "html     $html"
if command -v wslpath >/dev/null; then
  echo "windows  $(wslpath -w "$out")"
  echo "windows  $(wslpath -w "$html")"
fi
