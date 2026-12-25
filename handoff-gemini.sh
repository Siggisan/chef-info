#!/usr/bin/env bash
# Uebergibt HANDOFF.md an Gemini (agy -p) und speichert die Antwort in HANDOFF_RESULT.md.
# Aufruf: ./handoff-gemini.sh [--ja]   (--ja ueberspringt die Rueckfrage)
set -euo pipefail
cd "$(dirname "$0")"

command -v agy >/dev/null || { echo "agy fehlt. Einrichtung: https://antigravity.google/docs" >&2; exit 1; }
[ -s HANDOFF.md ] || { echo "HANDOFF.md fehlt oder ist leer." >&2; exit 1; }

if [ "${1:-}" != "--ja" ]; then
  echo "----- Das geht an Google -----"
  cat HANDOFF.md
  echo "------------------------------"
  read -r -p "Senden? (ja/nein) " antwort
  [ "$antwort" = "ja" ] || { echo "Abgebrochen."; exit 1; }
fi

# Leerer Arbeitsordner: Gemini sieht nur die Kopie, nicht das Projekt.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp HANDOFF.md "$tmp/"
auftrag="Lies HANDOFF.md und bearbeite den naechsten Schritt. Aendere keine Dateien und fuehre keine Befehle aus, liefere nur Vorschlaege als Text."

if ! (cd "$tmp" && agy --sandbox -p "$auftrag") > "$tmp/antwort" || [ ! -s "$tmp/antwort" ]; then
  echo "Keine Antwort von agy. Angemeldet? Einmal 'agy' starten. HANDOFF_RESULT.md bleibt unveraendert." >&2
  exit 1
fi
cp "$tmp/antwort" HANDOFF_RESULT.md
echo "Antwort gespeichert in HANDOFF_RESULT.md"
