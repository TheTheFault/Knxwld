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
VER=$(TZ=Europe/Berlin date "+%d.%m.%Y, %H:%M Uhr")
VERS=$(TZ=Europe/Berlin date "+%d.%m. %H:%M")
SWV=$(date -u +%Y%m%d%H%M%S)
sed -i "s/__SWV__/$SWV/g" "$OUT/sw.js"   # neuer Cache-Name je Build (Offline-Modus)
printf '%s\n' "$VERS" > "$OUT/version.txt"  # Startseite prüft das für automatische Updates
python3 - "$P/tagesseite/index.html" "$OUT/index.html" "$VER" "$VERS" <<'PY'
import sys
src, dst, ver, vers = sys.argv[1:]
h = open(src, encoding="utf-8").read()
h = h.replace("__BUILDS__", vers)  # kurz, oben rechts auf der Startseite
h = h.replace("__BUILD__", ver)  # Versionsangabe unten auf der Startseite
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
# Offline-Modus + Selbst-Update: Service Worker (network-first) und Versionsprüfung beim Zurückkehren
sw = """<script>
if('serviceWorker' in navigator)addEventListener('load',()=>navigator.serviceWorker.register('sw.js').catch(()=>{}));
(function(){const MY=%r;let hid=0;
 async function check(){try{const r=await fetch('version.txt?'+Date.now(),{cache:'no-store'});if(!r.ok)return;const v=(await r.text()).trim();
  if(v&&v!==MY){if(location.hash==='#start'||!location.hash)location.reload();else if(!document.getElementById('updBar')){const b=document.createElement('button');b.id='updBar';b.textContent='Neue Version – tippen zum Laden';b.onclick=()=>location.reload();document.body.appendChild(b)}}}catch(e){}}
 document.addEventListener('visibilitychange',()=>{if(document.visibilityState==='hidden')hid=Date.now();else if(hid&&Date.now()-hid>60000)check()});
 addEventListener('online',check);setTimeout(check,4000);
})();
</script>
""" % vers
assert "</body>" in h
h = h.replace("</body>", sw + "</body>", 1)
open(dst, "w", encoding="utf-8").write(h)
PY
echo "gebaut in $OUT"
