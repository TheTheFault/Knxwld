#!/usr/bin/env bash
# Baut die GitHub-Pages-Seite "Mein Tag kompakt" aus den Projektquellen.
# Aufruf: bash /mnt/project-files/knxwld/build.sh <Zielordner = Klon des Repos TheTheFault/Knxwld>
set -euo pipefail
P=/mnt/project-files
OUT=${1:?Zielordner angeben}
cp "$P/quiz/index.html"     "$OUT/quiz.html"
cp "$P/merkfeld/index.html" "$OUT/merkfeld.html"
cp "$P/mathe/index.html"    "$OUT/mathe.html"
cp "$P/knxwld/static/"*     "$OUT/"
touch "$OUT/.nojekyll"
python3 - "$P/tagesseite/index.html" "$OUT/index.html" <<'PY'
import sys
src, dst = sys.argv[1:]
h = open(src, encoding="utf-8").read()
tags = """<link rel="manifest" href="manifest.webmanifest">
<link rel="apple-touch-icon" href="icon-180.png">
<link rel="icon" type="image/png" href="icon-192.png">
<meta name="apple-mobile-web-app-capable" content="yes">
<meta name="mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-title" content="Mein Tag">
<meta name="apple-mobile-web-app-status-bar-style" content="default">
<meta name="theme-color" content="#ffffff" media="(prefers-color-scheme: light)">
<meta name="theme-color" content="#0d0e18" media="(prefers-color-scheme: dark)">
"""
if 'rel="manifest"' not in h:
    assert "</title>" in h
    h = h.replace("</title>", "</title>\n" + tags, 1)
open(dst, "w", encoding="utf-8").write(h)
PY
echo "gebaut in $OUT"
