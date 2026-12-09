# Knxwld – Mein Tag kompakt

Persönliche Tages-App (Nachrichten, Quiz, Merkfeld, Länderquiz, Mathe-Trainer), gehostet über GitHub Pages.

- `index.html` – Startseite mit Tab-Leiste und Nachrichten (`<script id="newsData">`)
- `quiz.html`, `merkfeld.html`, `mathe.html` – per iframe eingebunden
- `manifest.webmanifest`, `icon-*.png` – für „Zum Home-Bildschirm“ am iPhone

Gebaut aus den Projektquellen mit `build.sh` (fügt die iPhone-Tags in `index.html` ein).
