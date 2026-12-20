# Yamato Installer

Öffentlicher Starter für den privaten Yamato-Desktop. Er lädt das neueste freigegebene Paket von GitHub, vergleicht dessen SHA-256-Prüfsumme mit den Release-Metadaten und startet den Assistenten. Für den Download brauchst du Zugriff auf das private Projekt. Der Starter verwendet eine vorhandene GitHub-CLI-Anmeldung. Andernfalls erscheint ein QR-Code für https://github.com/login/device. Am Handy den angezeigten Einmalcode eingeben und nur „Yamato Setup b3luckyworks“ bestätigen. Der QR-Code enthält nur die öffentliche Adresse. Ohne Kamera die Adresse direkt öffnen. Die Anmeldung benötigt auf dem Arch-Stick weder gh noch qrencode. Der Starter speichert die neuen Zugangsdaten nicht. Strg+C bricht ab. Mit `--qr` als erster Option eine neue Anmeldung starten oder mit `--token` einen auf das Projekt beschränkten Token mit **Contents: Read** verdeckt eingeben.

## Yamato Setup 2.0.1

    curl -fsSL https://b3luckyworks.github.io/yamato-installer/i | bash

QR-Anmeldung mit Vorschau für ein bereits installiertes P1:

    curl -fsSL https://b3luckyworks.github.io/yamato-installer/i | bash -s -- --qr --current --profile p1 --sddm --preview-only

Für einen neuen Code den Starter erneut ausführen. Die Geräteanmeldung setzt die private GitHub-App und ein berechtigtes Konto voraus. Einmalcodes und Tokens nie weitergeben.

Die Rust/Ratatui-Oberfläche startet automatisch. Der bisherige Schalter `--setup-2` bleibt als Alias erhalten. Vorschau für ein installiertes ThinkPad P1 ohne Paket- oder Datenträgeränderungen:

    curl -fsSL https://raw.githubusercontent.com/b3luckyworks/yamato-installer/main/install.sh | bash -s -- --current --profile p1 --sddm --preview-only

Mit Esc schließen oder F5 und Enter für die reine Vorschau. Ohne `--preview-only` folgt die tatsächliche Installation. `--current` partitioniert nicht. Auf der offiziellen Arch-ISO für x86_64 führt `--live` nach der Desktop-Auswahl in das eingebettete Archinstall-Terminal. ARM64 benötigt ein vorhandenes Basissystem. `--classic-menu` verwendet das bisherige Menü.

Der automatisierte VM-Test deckt eine vorbereitete ext4-Installation mit UEFI, den Erhalt der zweiten Testplatte und den Start ohne ISO ab. Grafische Anmeldung, physische Hardware, LUKS, Btrfs und optionale AUR-Anwendungen sind separat zu prüfen.

## Kurzer Startlink (GitHub Pages)

Der Ordner `docs/` enthält einen kleinen öffentlichen HTTPS-Starter. In Settings → Pages → Deploy from a branch → main → /docs einmalig aktivieren. Dann ist der Link (nach Veröffentlichung) verfügbar:

    curl -fsSL https://b3luckyworks.github.io/yamato-installer/i | bash

Der Starter lädt das aktuelle originale Installationsskript erst vollständig herunter. Die private Release-Anmeldung und die SHA-256-Prüfung bleiben unverändert. Eine eigene Domain kann später über GitHub Pages konfiguriert werden, sobald sie vorhanden und per DNS verifiziert ist.

## Start

Auf dem offiziellen Arch-Livemedium zuerst Netzwerk und Uhrzeit prüfen. Auf bestehenden Arch-Systemen als normaler Benutzer starten. Bash, curl, Python ab 3.11 und coreutils werden benötigt.

    curl -fsSL https://raw.githubusercontent.com/b3luckyworks/yamato-installer/main/install.sh | bash

**Ab 1.13.0** beginnt die Neuinstallation auf dem Arch-Stick mit Arch Linux Minimal. Nach der Installation folgen die optionale Auswahl der Daten- und KI-Partitionen und das Yamato-Menü. Auf einem bereits installierten Arch öffnet sich direkt das Yamato-Menü.

Im Yamato-Menü wechselst du mit den Pfeiltasten zwischen Bereichen und Einträgen. Mit der Leertaste wählst du Komponenten aus. Mit `/` suchst du, mit `F5` oder `P` prüfst du die Auswahl. `Q` beendet das Menü. Eine bereits abgeschlossene Arch-Installation bleibt erhalten. Ab 1.14.6 startet Enter in der Vorschau die ausgewählte Installation ohne weitere Eingabe von `START` oder `YAMATO`. Auf dem laufenden Arch bestätigt sudo zu Beginn einmal die Anmeldung; das normale Terminal-Ticket wird während des Vorgangs aktuell gehalten und am Ende verworfen. Abweichende sudo-Regeln können weitere Eingaben verlangen. AUR-Rezeptprüfungen und Wechsel des Display-Managers bleiben interaktiv.

Auf einem bestehenden Arch kannst du **Nur Apps und Extras** wählen. Dabei bleibt die Desktop-Einrichtung aus. Die Paketinstallation umfasst ein vollständiges Systemupdate über pacman. Mit `--live --menu` oder `--current --menu` kannst du den Modus vorgeben. Das Release öffnet auch ohne `--menu` die Ratatui-Auswahl. Bei `--live` wählst du die Laufwerke weiterhin selbst.

Mit `--check` endet das Programm nach der Vorschau. Wer den Starter vorab lesen möchte, kann ihn separat speichern.

    curl -fsSLo yamato.sh https://raw.githubusercontent.com/b3luckyworks/yamato-installer/main/install.sh
    less yamato.sh
    bash yamato.sh --check

## Bestehendes ThinkPad P1 Gen 8 reparieren

Im bereits installierten Arch als normaler Benutzer (nicht root und nicht im Livemedium):

    curl -fsSL https://raw.githubusercontent.com/b3luckyworks/yamato-installer/main/install.sh | bash -s -- --current --menu --p1 --profile p1 --sddm

Wähle Hyprland + Yamato. Das P1-Profil verwendet 125 % Skalierung (ab Yamato 1.14.10) am internen Display; externe Monitore werden automatisch positioniert. Die gebündelten Apps einschließlich Walker/Elephant, Wlogout und Hyprlock sind im vollständigen Desktop-Pfad eingeplant. Bei AUR-Paketen werden ggf. Bestätigungen für den geprüften Build von yay benötigt. Chrome ist auf x86_64 vorausgewählt, weitere Browser optional. Bei Fehlern einzelner Apps werden die übrigen eingerichtet und die fehlgeschlagenen am Ende gemeldet. Keine Neuinstallation, Partitionierung oder Änderung der fstab. Verwaltete Desktop-Dateien werden gesichert; persönliche Änderungen vorher separat sichern. Ab 1.14.7 aktiviert die vollständige Desktop-Installation Bluetooth über BlueZ, blendet bei Standard-GRUB die unterstützten EFI-BootNext-Einträge aus und tauscht im P1-Hyprland-Profil linke Alt- und Super-Taste. Walker erhält explizite Einstellungen zum Schließen und startet Elephant bei einer Reparatur in der laufenden Sitzung. Melde dich anschließend neu an.

## Neuinstallation mit archinstall

Starte das offizielle x86_64-Livemedium im gewünschten Bootmodus und prüfe Internetverbindung und Uhrzeit. Dieser Aufruf wählt SDDM für das spätere Yamato-Menü vor.

    curl -fsSL https://raw.githubusercontent.com/b3luckyworks/yamato-installer/main/install.sh | bash -s -- --sddm

1. **Arch Linux Minimal installieren.** Sichere deine Daten. Öffne mit `ARCHINSTALL` die geführte Installation. Minimal, NetworkManager und PipeWire sind vorausgewählt. Wähle in archinstall nur die Systemplatte. **Andere Laufwerke sind hier nicht gesperrt.** Prüfe Modell, Größe, Seriennummer und alle Löschmarkierungen. Lege Dateisystem, Verschlüsselung, Bootloader, Sprache, Tastatur und ein Konto mit sudo fest. Wähle nach erfolgreicher Installation **Exit** und lass das System unter `/mnt` eingehängt. Starte noch nicht neu.
2. **Daten und KI zuordnen.** Externe Datenlaufwerke kannst du jetzt anschließen. Mit **A** zeigst du geeignete Partitionen an. Mit **Enter** überspringst du den Schritt. Wähle für Daten (`/mnt/data`) und KI-Modelle (`/mnt/ai`) jeweils eine eigene Partition oder **0** zum Überspringen. Der Modellordner für Yamato AI Control ist `/mnt/ai/Yamato-AI`.
3. **Yamato einrichten.** Wähle Hardwarepakete, Anmeldung, Apps und Theme. Prüfe mit **F5** die Vorschau und bestätige mit **Enter** (ab 1.14.6). Bei mehreren Benutzerkonten wählst du das gewünschte Konto aus. Die Menüfreigabe übernimmt die Zusatzlaufwerke in die fstab des Zielsystems und startet das Paketupdate. Starte nach erfolgreichem Abschluss neu.

Die Zusatzauswahl unterstützt vorhandene Partitionen mit ext4, XFS, Btrfs oder exFAT und eindeutiger UUID. Bereits verwendete Laufwerke werden ausgeblendet. Yamato formatiert die Zusatzpartitionen nicht und kopiert keine Daten darauf. Ab dem nächsten Start bindet systemd sie bei Bedarf ein. Leere Laufwerke und verschlüsselte Container werden in diesem Schritt nicht eingerichtet.

Yamato verwendet die installierte Basis weiter. Es partitioniert kein zweites Mal, setzt keine Zugangsdaten neu und aktiviert keinen konkurrierenden Netzwerkdienst. Der Desktop bringt NetworkManager als Paket mit. Für die WiFi-Control-App wird ein aktiver NetworkManager benötigt. Fehlende PulseAudio-Kompatibilität wird über PipeWire ergänzt. Beim ersten Einrichten übernimmt Hyprland ein erkennbares System-Tastaturlayout. Bei unbekannter Zuordnung gilt die deutsche Yamato-Vorgabe. Vorhandene Tastaturdateien und die Regeln für einzelne Geräte bleiben erhalten.

**Fortsetzen nach Unterbrechung** geht bei vollständig eingehängtem Arch-System samt den in der fstab genannten Systempartitionen. Prüfe das Ziel mit `findmnt -R /mnt`. Mit diesem Aufruf kannst du bei der Auswahl der Zusatzlaufwerke fortsetzen. Die Partitionierung wird übersprungen. Bereits übernommene fstab-Einträge bleiben erhalten.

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
