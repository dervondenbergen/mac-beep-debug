#!/bin/bash
# Sammelt alle System-Warntöne der letzten Zeit samt Auslöser.
# Ergebnis: ~/Desktop/beep-log.txt + Zwischenablage
ZEIT="${1:-1d}"
OUT="$HOME/Desktop/beep-log.txt"

{
  echo "=== Beep-Log $(date '+%Y-%m-%d %H:%M') | Zeitraum: letzte $ZEIT | macOS $(sw_vers -productVersion) ==="
  echo
  echo "--- Warntöne pro App ---"
  /usr/bin/log show --last "$ZEIT" --style compact \
    --predicate 'process == "systemsoundserverd" AND eventMessage CONTAINS "Incoming Request" AND eventMessage CONTAINS "actionID 4096"' \
    | grep -oE 'inClientPID [0-9]+\([^)]*\)' | sed -E 's/inClientPID [0-9]+\(//; s/\)$//' | sort | uniq -c | sort -rn
  echo
  echo "--- Jeder Warnton mit Tastatur-Events davor ---"
  /usr/bin/log show --last "$ZEIT" --style compact \
    --predicate '(process == "systemsoundserverd" AND eventMessage CONTAINS "Incoming Request" AND eventMessage CONTAINS "actionID 4096") OR (process == "WindowServer" AND (eventMessage CONTAINS "kCGSEventKeyDown" OR eventMessage CONTAINS "kCGSEventFlagsChanged"))' \
    | grep -B3 "Incoming Request" \
    | sed -E 's/\[com\.apple\.[^]]*\] //; s/, inBehavior.*//; s/delivery manager destinations for //; s/; token: [^>]*//; s/ +SSServerImp\.cpp:[0-9]+ +-> / /'
} > "$OUT" 2>&1

pbcopy < "$OUT"
echo "Fertig: $(grep -c 'Incoming Request' "$OUT") Warntöne gefunden."
echo "Gespeichert in $OUT und in die Zwischenablage kopiert."
