# Yamato Installer

Öffentlicher Starter für den privaten Yamato-Desktop. Er lädt das neueste freigegebene Paket von GitHub, vergleicht dessen SHA-256-Prüfsumme mit den Release-Metadaten und startet den Assistenten. Für den Download brauchst du Zugriff auf das private Projekt. Der Starter nutzt eine vorhandene GitHub-CLI-Anmeldung oder fragt verdeckt nach einem kurzlebigen, auf das Projekt begrenzten Token mit **Contents: Read**.

## Start

Auf dem offiziellen Arch-Livemedium zuerst Netzwerk und Uhrzeit prüfen. Auf bestehenden Arch-Systemen als normaler Benutzer starten. Bash, curl, Python ab 3.11 und coreutils werden benötigt.

    curl -fsSL https://raw.githubusercontent.com/b3luckyworks/yamato-installer/main/install.sh | bash

Ohne Optionen öffnet sich ab Version 1.10.0 das Terminalmenü. Mit den Pfeiltasten wechselst du zwischen Bereichen und Einträgen. Mit der Leertaste wählst du Komponenten aus. Mit `/` suchst du, mit `F5` oder `P` prüfst du die Auswahl. Mit `Q` brichst du im Menü ab. Nach der Vorschau geht es mit Enter und der Eingabe von `START` weiter.

Auf einem bestehenden Arch kannst du **Nur Apps und Extras** wählen. Dabei bleibt die Desktop-Einrichtung aus. Die Paketinstallation umfasst ein vollständiges Systemupdate über pacman. Mit `--live --menu` oder `--current --menu` kannst du den Modus vorgeben. Ohne `--menu` behalten diese beiden Optionen den bisherigen Ablauf im Terminal.

Mit `--check` endet das Programm nach der Vorschau. Wer den Starter vorab lesen möchte, kann ihn separat speichern.

    curl -fsSLo yamato.sh https://raw.githubusercontent.com/b3luckyworks/yamato-installer/main/install.sh
    less yamato.sh
    bash yamato.sh --check

## Installation

- Arch-Livemedium auf x86_64 mit GDM: `bash yamato.sh --live --gdm`
- Bereits eingerichtetes Arch oder Arch Linux ARM: `bash yamato.sh --current`
- Bei nicht erkannter externer Radeon zusätzlich `--radeon` angeben.

Vorher Daten sichern. In archinstall nur die gewünschte Systemplatte auswählen. Andere Laufwerke sind nicht automatisch gesperrt. Am Ende **Exit** wählen, damit Yamato vor dem Neustart eingerichtet wird. ARM64 benötigt eine gerätespezifische Arch-Basis. Kein 32-Bit-x86.

Der öffentliche Starter enthält keine Zugangsdaten oder persönlichen Desktop-Dateien. Die Prüfung des Archivs ersetzt keine Prüfung des Starters selbst.
