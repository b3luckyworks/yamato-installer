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

## Neuinstallation mit archinstall

Vom offiziellen Arch-Stick auf x86_64 im gewünschten Bootmodus starten, eine Internetverbindung herstellen und die Uhrzeit prüfen. Dieser Aufruf öffnet das Yamato-Menü mit vorausgewähltem SDDM.

    curl -fsSL https://raw.githubusercontent.com/b3luckyworks/yamato-installer/main/install.sh | bash -s -- --sddm

1. Unter **Themes** das Startdesign wählen, die Pakete mit **F5** prüfen und mit **Enter** und `START` fortfahren. Erst `ARCHINSTALL` öffnet die geführte Basisinstallation.
2. In archinstall sind **Minimal**, **NetworkManager** und **PipeWire** vorausgewählt. Du kannst sie ändern. Prüfe Sprache, Tastatur, Spiegelserver, Systemlaufwerk, Partitionen und Dateisystem, Verschlüsselung, Bootloader, Kernel, Hostname, Zeitzone, Netzwerk und Zusatzpakete. Lege ein normales Konto mit sudo und Passwort an. Für ein bereits vorbereitetes Layout muss das Ziel unter `/mnt` liegen.
3. **Löschmarkierungen und Laufwerk vor dem Bestätigen kontrollieren.** Andere SSDs und externe Datenträger sind nicht gesperrt. Yamato wählt kein Laufwerk aus.
4. Nach erfolgreicher Installation **Exit** wählen. Das System muss eingehängt bleiben. Jetzt liest Yamato die Einstellungen des Zielsystems. Bei einem einzigen passenden Konto geht es automatisch weiter. Bei mehreren Konten wählst du eines aus. Die Passwörter bleiben bei archinstall.
5. Hinweise zu sudo, Netzwerk, Bootloader und Systempartitionen prüfen. Mit `YAMATO` die Paketinstallation und die Einrichtung des Benutzerprofils starten. Erst nach erfolgreichem Abschluss neu starten.

Yamato verwendet die installierte Basis weiter. Es partitioniert kein zweites Mal, setzt keine Zugangsdaten neu und aktiviert keinen konkurrierenden Netzwerkdienst. Der Desktop bringt NetworkManager als Paket mit. Für die WiFi-Control-App wird ein aktiver NetworkManager benötigt. Fehlende PulseAudio-Kompatibilität wird über PipeWire ergänzt. Beim ersten Einrichten übernimmt Hyprland ein erkennbares System-Tastaturlayout. Bei unbekannter Zuordnung gilt die deutsche Yamato-Vorgabe. Vorhandene Tastaturdateien und die Regeln für einzelne Geräte bleiben erhalten.

**Fortsetzen nach Unterbrechung** geht bei vollständig eingehängtem Arch-System samt den in der fstab genannten Systempartitionen. Prüfe das Ziel mit `findmnt -R /mnt`. Mit diesem Aufruf kannst du Apps und Theme erneut auswählen, ohne die Partitionierung aufzurufen.

    curl -fsSL https://raw.githubusercontent.com/b3luckyworks/yamato-installer/main/install.sh | bash -s -- --target /mnt --menu --sddm

Die Prüfung erkennt typische Kernel- und Startdateien. Ob die Firmware wirklich von der gewählten SSD startet, zeigt erst der Neustart. Für ARM64 wird weiterhin eine gerätespezifische Arch-Basis benötigt.

## SDDM und der Yamato Theme Manager

Im Menü wählst du **SDDM · Yamato**, **GDM** oder **Anmeldung unverändert**. Bei unveränderter Anmeldung ohne vorhandenen Display Manager bleibt die Textanmeldung.

Auf einem bestehenden Arch mit Hyprland und UWSM diesen Befehl einmal als normaler Benutzer ausführen. Er aktualisiert das System mit Pacman, installiert SDDM und den Yamato Theme Manager samt Bildern und richtet den grafischen Start ein. Die persönliche Hyprland-Konfiguration bleibt erhalten.

    curl -fsSL https://raw.githubusercontent.com/b3luckyworks/yamato-installer/main/install.sh | bash -s -- --sddm-only

Bestätige mit `SDDM` und bei einem Wechsel des Anmeldemanagers zusätzlich mit `WECHSEL`. Schließe einen bereits offenen Theme Manager und öffne ihn neu. Bei Konflikten mit Autologin oder einer vorrangigen Theme-Einstellung die gemeldete Datei prüfen. Der Installer beendet die laufende Sitzung nicht.

**Ein Konto steuert den Anmeldebildschirm für den gesamten Computer.** Nach der Einrichtung ist das das ausgewählte Yamato-Konto. Ändere ein Design im Theme Manager. Beim nächsten Anzeigen von SDDM erscheinen dessen Foto, Akzent und Hell-Dunkel-Modus. Ein Neustart des Dienstes ist unnötig. Die Bildschirmsperre einer laufenden Sitzung ist eine eigene Anwendung.

Alle 36 Vorgaben sind verfügbar. Das Basisdesign Yamato nutzt wie bei einer frischen Desktop-Installation das Slate-Foto. Private Bilder aus dem Home-Verzeichnis werden nicht veröffentlicht. SDDM liest den Namen der Auswahl aus `/var/lib/yamato-sddm/theme.ini`. Die Fotos und das Anmeldeprogramm liegen getrennt unter `/usr/share/sddm/themes/yamato`. Die Einrichtung schreibt außerdem `/etc/sddm.conf.d/99-yamato.conf`. Bei fehlender Auswahl oder fehlendem Bild erscheint das gezeichnete Bergmotiv.

Für die Vorschau in einer laufenden Sitzung keine echten Anmeldedaten eingeben.

    sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/yamato

**Hyprland (uwsm-managed)** ist vorausgewählt. Nach der echten Anmeldung in Kitty kannst du die laufende Sitzung prüfen.

    uwsm check is-active -v hyprland.desktop && hyprctl version

Falls die Anmeldung scheitert, mit Strg+Alt+F3 zur Textkonsole wechseln und `journalctl -b -u sddm` prüfen. Um zum Standarddesign zurückzukehren, `sudo mv /etc/sddm.conf.d/99-yamato.conf /etc/sddm.conf.d/99-yamato.conf.off` ausführen und neu starten. War bislang GDM eingerichtet und ist es noch installiert, kann `sudo systemctl enable --force gdm.service` es für den nächsten Start wieder aktivieren.

## Weitere Aufrufe mit dem gespeicherten Starter

- Arch-Livemedium auf x86_64 mit GDM: `bash yamato.sh --live --gdm`
- Bereits eingerichtetes Arch oder Arch Linux ARM: `bash yamato.sh --current`
- Bei nicht erkannter externer Radeon zusätzlich `--radeon` angeben.

Der öffentliche Starter enthält keine Zugangsdaten oder persönlichen Desktop-Dateien. Die Prüfung des Archivs ersetzt keine Prüfung des Starters selbst.
