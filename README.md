# Yamato Installer

Öffentlicher Starter für den privaten Yamato-Desktop. Er lädt das neueste freigegebene Paket von GitHub, vergleicht dessen SHA-256-Prüfsumme mit den Release-Metadaten und startet den Assistenten. Für den Download brauchst du Zugriff auf das private Projekt. Der Starter nutzt eine vorhandene GitHub-CLI-Anmeldung oder fragt verdeckt nach einem kurzlebigen, auf das Projekt begrenzten Token mit **Contents: Read**.

## Start

Auf dem offiziellen Arch-Livemedium zuerst Netzwerk und Uhrzeit prüfen. Auf bestehenden Arch-Systemen als normaler Benutzer starten. Bash, curl, Python ab 3.11 und coreutils werden benötigt.

    curl -fsSL https://raw.githubusercontent.com/b3luckyworks/yamato-installer/main/install.sh | bash

Ohne Optionen erscheint vor der Installation eine Paketvorschau. Mit `--check` endet das Programm nach der Vorschau. Wer den Starter vorab lesen möchte, kann ihn separat speichern.

    curl -fsSLo yamato.sh https://raw.githubusercontent.com/b3luckyworks/yamato-installer/main/install.sh
    less yamato.sh
    bash yamato.sh --check

## Installation

- Arch-Livemedium auf x86_64 mit GDM: `bash yamato.sh --live --gdm`
- Bereits eingerichtetes Arch oder Arch Linux ARM: `bash yamato.sh --current`
- Bei nicht erkannter externer Radeon zusätzlich `--radeon` angeben.

Vorher Daten sichern. In archinstall nur die gewünschte Systemplatte auswählen. Andere Laufwerke sind nicht automatisch gesperrt. Am Ende **Exit** wählen, damit Yamato vor dem Neustart eingerichtet wird. ARM64 benötigt eine gerätespezifische Arch-Basis. Kein 32-Bit-x86.

Der öffentliche Starter enthält keine Zugangsdaten oder persönlichen Desktop-Dateien. Die Prüfung des Archivs ersetzt keine Prüfung des Starters selbst.
