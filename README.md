# mac-beep-debug

Debugging eines MacBooks (von einer Freundin), das scheinbar grundlos den **System-Warnton** abspielt, meist **3 Beeps hintereinander**. Das passiert auch, wenn niemand etwas macht oder nur Medien laufen.

Offene Apps bei ihr: **Word, Teams, Safari, Zotero** (inkl. Zotero-Word-Plugin).

## Weiterarbeiten auf einem anderen Computer

```bash
gh repo clone dervondenbergen/mac-beep-debug
cd mac-beep-debug
claude
```

Dann zu Claude z. B. sagen: *„Lies die README, hier ist das Beep-Log meiner Freundin: …“* und die Ausgabe von `beep-log.sh` einfügen.

## Was zu tun ist

1. **Warten**, bis die Beeps bei ihr wieder auftreten.
2. **Bei ihr im Terminal ausführen** (direkt oder per Bildschirmfreigabe):
   ```bash
   curl -fsSL https://gist.githubusercontent.com/dervondenbergen/5bd5402b2d91d7aac5c50a0c246d1754/raw/beep-log.sh | bash
   ```
   Für einen längeren Zeitraum: `… | bash -s 3d` (Standard ist `1d`).
3. Das Ergebnis liegt dann **in ihrer Zwischenablage** und unter `~/Desktop/beep-log.txt`.
4. **Log zurückholen**:
   - per Bildschirmfreigabe: die Zwischenablage ist geteilt, also bei mir Cmd+V,
   - oder sie schickt es per WhatsApp, Mail oder AirDrop.
5. Log an Claude geben und auswerten (siehe unten).

Gist: <https://gist.github.com/dervondenbergen/5bd5402b2d91d7aac5c50a0c246d1754> (secret). Das Skript liegt identisch auch hier im Repo: [`beep-log.sh`](beep-log.sh). Wenn du es änderst, den Gist auch aktualisieren: `gh gist edit 5bd5402b2d91d7aac5c50a0c246d1754 beep-log.sh`.

## Was das Skript ausgibt

1. **Warntöne pro App**: Anzahl der Beeps je auslösender App.
2. **Jeder Warnton mit den 3 Tastatur-Events davor.**

## Auswertung: Erkenntnisse bisher

### Wo die Infos im Log stehen

- `systemsoundserverd` spielt alle System-Töne ab.
- `Incoming Request : actionID 4096, inClientPID <PID>(<App>)` steht für einen **Warnton**. `4096` = `0x1000` = `kSystemSoundID_UserPreferredAlert`. Der App-Name steht direkt dabei, `ps` ist nicht nötig.
- Andere actionIDs (z. B. `5030`, `5035`) mit Client `NotificationCenter` sind **Mitteilungstöne**. Die App steht in `usernoted` → `Presenting <NotificationRecord app:"…">`.
- `WindowServer` … `kCGSEventKeyDown` / `kCGSEventFlagsChanged` + `pid` zeigt Tastendrücke und Modifier-Tasten, inklusive der App, die den Fokus hat. Welche Taste gedrückt wurde, loggt macOS nicht.

### So interpretiert man es

| Muster im Log | Bedeutung |
|---|---|
| KeyDown an dieselbe App **< 50 ms** vor dem Beep | Ein Tastendruck, mit dem die App nichts anfangen kann. Bei mir getestet: Safari (Modifier gehalten + 8 Tasten ohne Shortcut) und Teams (Tastenkürzel ohne Funktion). |
| Beeps im Abstand von **genau ~0,08 s** | Tastenwiederholung, also eine Taste wird gehalten oder hängt. |
| **Kein KeyDown** davor | Die App beept von sich aus, also ein Software-Problem (Verdacht: Word + Zotero, versteckter Dialog, Teams). |
| KeyDown davor, obwohl **niemand am Laptop** war | Hardware: hängende Taste, Flüssigkeitsschaden, Bluetooth-Tastatur in der Tasche o. Ä. |
| **Gar kein** Warnton im Log zur Zeit des Geräuschs | Kein System-Warnton. Dann eher Lade-Ton (Netzteil-Wackelkontakt), Mitteilung oder App-eigenes Audio. |

### Nützliche Einzelbefehle

Wichtig: In zsh ist `log` ein eingebauter Befehl. Deshalb immer **`/usr/bin/log`** verwenden.

Alles rund um einen bestimmten Beep anzeigen (Zeit anpassen, Rauschen rausfiltern):

```bash
/usr/bin/log show --start "2026-12-07 20:34:26" --end "2026-12-07 20:34:30" --style compact \
  --predicate 'processID == <PID> OR process == "WindowServer" OR (process == "systemsoundserverd" AND eventMessage CONTAINS "Incoming Request")' \
  | grep -v Multitouch
```

Ignorierbares Rauschen: `runningboardd`, `gamepolicyd`, `audiomxd`, `corespeechd`, `Multitouch`.

## Weitere Tests, falls das Log nicht reicht

- **Warnton ändern** (Systemeinstellungen → Ton → Warnton, z. B. „Sosumi“): Klingt das Geräusch danach anders, ist es sicher der Warnton.
- **Tastaturübersicht** einblenden und schauen, ob Tasten von selbst aufleuchten.
- **Bluetooth-Geräte** prüfen.
- **Zotero einen Tag beenden** und schauen, ob die Beeps weg sind.
- **Versteckte Dialoge** in Word, Zotero und Teams suchen (Menü *Fenster*).
- Laptop eine Weile **ohne Netzteil** betreiben (Lade-Ton ausschließen).
