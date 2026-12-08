#!/usr/bin/env bash
# Contact sheet of a built PDF, to check the pages without opening it.
#   preview.sh <file.pdf> <out-dir> [first-page] [last-page]
# Writes <out-dir>/sheet.png (pages side by side, 45 dpi) and prints the page count.
# The image `sharing-preview` is built once from preview.Dockerfile and reused afterwards.
set -euo pipefail
pdf=$(cd "$(dirname "${1:?usage: preview.sh <file.pdf> <out-dir> [first] [last]}")" && pwd)/$(basename "$1")
out=${2:?out-dir}; mkdir -p "$out"; out=$(cd "$out" && pwd)
first=${3:-1}; last=${4:-0}
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
docker image inspect sharing-preview >/dev/null 2>&1 ||
  docker build -q -t sharing-preview -f "$here/preview.Dockerfile" "$here" >/dev/null
range=(-f "$first"); ((last > 0)) && range+=(-l "$last")
docker run --rm -u "$(id -u):$(id -g)" -v "$(dirname "$pdf"):/in:ro" -v "$out:/out" sharing-preview sh -c '
  pdfinfo "/in/$1" | grep Pages
  rm -f /out/p-*.png
  pdftoppm -r 45 -png "$2" "$3" ${4:+"$4"} ${5:+"$5"} "/in/$1" /out/p
  magick /out/p-*.png +append /out/sheet.png' sh "$(basename "$pdf")" "${range[@]}"
echo "sheet    $out/sheet.png"
