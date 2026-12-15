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

## SDDM im Yamato-Stil

Ab 1.11.0 wählst du in der Übersicht **SDDM · Yamato**, **GDM** oder **Anmeldung unverändert**. Bei einer Neuinstallation ohne Display Manager bleibt die Textanmeldung. Mit `--sddm` ist SDDM im Menü vorausgewählt.

    curl -fsSL https://raw.githubusercontent.com/b3luckyworks/yamato-installer/main/install.sh | bash -s -- --sddm

Auf einem bereits eingerichteten Arch mit Hyprland und UWSM kannst du ausschließlich die Anmeldung umstellen. Als normaler Benutzer ausführen. Das umfasst ein vollständiges Systemupdate mit `pacman -Syu --needed sddm`. Deine persönlichen Desktop-Dateien werden dabei nicht neu eingerichtet.

    curl -fsSL https://raw.githubusercontent.com/b3luckyworks/yamato-installer/main/install.sh | bash -s -- --sddm-only

Bestätige den Einzelaufruf mit `SDDM`. Bei einem anderen aktivierten Display Manager fragt der Installer zusätzlich nach `WECHSEL`. Er richtet den grafischen Systemstart ein und beendet keine laufende Sitzung. Bei Konflikten mit Autologin oder einer vorrangigen Theme-Einstellung zuerst die gemeldete Datei prüfen. Erst nach erfolgreichem Abschluss neu starten.

Am Anmeldebildschirm ist **Hyprland (uwsm-managed)** vorausgewählt. Die Sitzung startet nach der Passwortanmeldung über die mit Hyprland ausgelieferte Datei `hyprland-uwsm.desktop`. Das normale Hyprland bleibt wählbar. Fehlt der UWSM-Eintrag, erscheint ein Hinweis. Nach der Anmeldung in Kitty prüfen:

    uwsm check is-active -v hyprland.desktop && hyprctl version

Für die Theme-Vorschau ohne Neustart eignet sich `sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/yamato`. Im Testmodus keine echten Zugangsdaten eingeben. Der Installer verwaltet diesen Theme-Ordner und `/etc/sddm.conf.d/99-yamato.conf`. Das dunkle Anmeldedesign bleibt unabhängig vom persönlichen Desktop-Theme.

Falls die Anmeldung scheitert, mit Strg+Alt+F3 zur Textkonsole wechseln und `journalctl -b -u sddm` prüfen. Um zum Standarddesign zurückzukehren, `sudo mv /etc/sddm.conf.d/99-yamato.conf /etc/sddm.conf.d/99-yamato.conf.off` ausführen und neu starten. War bislang GDM eingerichtet und ist es noch installiert, kann `sudo systemctl enable --force gdm.service` es für den nächsten Start wieder aktivieren.

## Installation

- Arch-Livemedium auf x86_64 mit GDM: `bash yamato.sh --live --gdm`
- Bereits eingerichtetes Arch oder Arch Linux ARM: `bash yamato.sh --current`
- Bei nicht erkannter externer Radeon zusätzlich `--radeon` angeben.

Vorher Daten sichern. In archinstall nur die gewünschte Systemplatte auswählen. Andere Laufwerke sind nicht automatisch gesperrt. Am Ende **Exit** wählen, damit Yamato vor dem Neustart eingerichtet wird. ARM64 benötigt eine gerätespezifische Arch-Basis. Kein 32-Bit-x86.

Der öffentliche Starter enthält keine Zugangsdaten oder persönlichen Desktop-Dateien. Die Prüfung des Archivs ersetzt keine Prüfung des Starters selbst.
