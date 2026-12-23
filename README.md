<div align="center">

<img src="assets/branding/logo.png" alt="Logo von Denn's Erinnerung" width="220">

# Denn's Erinnerung

**Erinnert dich so lange, bis du bestätigst.**

Eine Erinnerungs-App für Android mit Nachhaken und Kalender-Regeln.

[![Neueste Version](https://img.shields.io/github/v/release/Cooper81/Denn-s-Erinnerung?style=flat-square&label=Version&color=818CF8)](https://github.com/Cooper81/Denn-s-Erinnerung/releases/latest)

**[Zur Homepage](https://cooper81.github.io/Denn-s-Erinnerung/)** · [Download](https://github.com/Cooper81/Denn-s-Erinnerung/releases/latest) · [Was ist neu?](CHANGELOG.md) · [Fehler melden](https://github.com/Cooper81/Denn-s-Erinnerung/issues)

</div>

## So sieht es aus

Bilder mit erfundenen Beispieldaten.

<table>
  <tr>
    <td width="33%" valign="top"><img src="docs/screenshots/startseite.png" alt="Startseite"><br><sub>Startseite</sub></td>
    <td width="33%" valign="top"><img src="docs/screenshots/eingabe.png" alt="Neues Ereignis"><br><sub>Neues Ereignis</sub></td>
    <td width="33%" valign="top"><img src="docs/screenshots/liste.png" alt="Liste für heute"><br><sub>Heute</sub></td>
  </tr>
  <tr>
    <td valign="top"><img src="docs/screenshots/kalender-regel.png" alt="Kalender-Regel"><br><sub>Kalender-Regel</sub></td>
    <td valign="top"><img src="docs/screenshots/einstellungen.png" alt="Einstellungen"><br><sub>Einstellungen</sub></td>
    <td valign="top"><img src="docs/screenshots/benachrichtigung.png" alt="Benachrichtigung mit drei Knöpfen"><br><sub>Benachrichtigung</sub></td>
  </tr>
</table>

## Funktionen

- **Ereignisse** mit Name, Notiz, Datum und Uhrzeit, beliebig viele
- **Einmalig, täglich, wöchentlich (an frei gewählten Wochentagen) oder monatlich**
- **Nachhaken:** erneut erinnern, bis du bestätigst oder so oft, wie du willst, im Abstand deiner Wahl
- **Drei Knöpfe** in der Benachrichtigung: Bestätigen, 30 Min. später, 5 Min. später
- **Kalender-Regeln:** Steht ein Wort im Kalender (zum Beispiel „Urlaub“), pausieren die Erinnerungen, oder du wirst an den Termin erinnert
- **Deutsch und Englisch**, 24 Stunden oder AM/PM, Ton und Vibration wählbar
- **Automatisches Update** direkt aus den Releases, mit Prüfsumme
- Alle Daten bleiben auf deinem Gerät. Keine Werbung, kein Tracking.

## Installieren

1. Von der [Release-Seite](https://github.com/Cooper81/Denn-s-Erinnerung/releases/latest) die passende Datei laden. Für fast alle heutigen Handys ist das `…-android-arm64-v8a.apk`, für ältere 32-Bit-Geräte `…-android-armeabi-v7a.apk`.
2. Die Datei öffnen und die Installation aus unbekannter Quelle erlauben.
3. In der App Benachrichtigungen erlauben und die Ausnahme von der Akku-Optimierung bestätigen, sonst kommen Erinnerungen verspätet.

Der Kalenderzugriff wird nur für Kalender-Regeln gebraucht und nur lesend benutzt.

## Selbst bauen

```sh
flutter pub get
flutter test
flutter build apk --release --split-per-abi
```

Ohne eigenen Schlüssel in `android/key.properties` entsteht ein Testbuild mit Debug-Signatur.

Ein Tag `vX.Y.Z` löst den Release-Ablauf aus. Er braucht die Repository-Secrets `ANDROID_KEYSTORE_BASE64` und `ANDROID_KEYSTORE_PASSWORD`.

---

Copyright (c) 2026 Cooper81
