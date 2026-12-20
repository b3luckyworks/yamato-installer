#!/usr/bin/env bash
# Yamato · the whole launcher must have arrived before any work starts.
yamato_start() (
    set +x
    set -euo pipefail
    local tool work key id sha tag old_mask channel=stable endpoint=latest
    local base=https://api.github.com/repos/b3luckyworks/yamato-hyprland/releases
    if [[ ${1:-} == --setup-2 ]]; then
        channel=setup2
        endpoint=tags/v2.0.0-rc.1
        shift
    fi
    case "${1:-}" in
        --help|-h)
            printf '%s\n' 'Yamato · Arch Linux' '--setup-2  Yamato Setup 2.0 RC 1 (optional, als erstes Argument)' '--preview-only  2.0-Menü ohne Änderungen ansehen' '--check    Paketvorschau' '--live     offizielles x86_64-Livemedium' '--current  vorhandenes Arch / Arch Linux ARM' '--menu     Terminalmenü' '--target /mnt   Eingehängtes Ziel nach archinstall einrichten' '--theme ID  Startdesign auswählen' '--gdm      zusätzlich GDM einrichten' '--sddm     SDDM mit Yamato und Hyprland (uwsm-managed)' '--sddm-only  SDDM und Theme Manager einrichten, inkl. Systemupdate' '--p1       ThinkPad-P1-Profil erzwingen' '--profile p1  P1-Profil (125 % intern)' '--radeon   externe Radeon vorbereiten'
            exit 0;;
    esac
    for tool in curl python3 sha256sum mktemp; do
        command -v "$tool" >/dev/null || { echo "Fehlt: $tool" >&2; exit 1; }
    done
    python3 -I -c 'import sys; sys.exit(0 if sys.version_info >= (3,11) else "Python 3.11 oder neuer erforderlich.")'
    if [[ " $* " != *" --check "* ]]; then
        # Keep archinstall interactive even when the script arrives via a pipe.
        exec </dev/tty || { echo 'Interaktives Terminal erforderlich.' >&2; exit 1; }
    fi
    old_mask=$(umask)
    umask 077
    work=$(mktemp -d /tmp/yamato.XXXXXXXX)
    trap 'rm -rf -- "$work"' EXIT
    if command -v gh >/dev/null && key=$(gh auth token --hostname github.com 2>/dev/null) && [[ -n "$key" ]]; then
        echo 'Verwende die vorhandene GitHub-Anmeldung.'
    else
        echo 'Das Yamato-Release ist privat. Verwende einen GitHub-Token mit Leserecht auf die Inhalte des Projekts.' >&2
        if command -v systemd-ask-password >/dev/null; then
            key=$(systemd-ask-password 'GitHub-Token' </dev/tty)
        else
            read -rsp 'GitHub-Token: ' key </dev/tty
            echo >&2
        fi
    fi
    [[ "$key" =~ ^[a-zA-Z0-9_]+$ ]] || { echo 'Ungültige Eingabe.' >&2; exit 1; }
    fetch() {
        printf 'Authorization: Bearer %s\n' "$key" |
            curl -q -fsSL --proto '=https' --proto-redir '=https' -H @- -H "Accept: $1" --connect-timeout 20 --retry 2 "$base/$2" -o "$work/$3"
    }
    fetch application/vnd.github+json "$endpoint" release.json || {
        echo 'GitHub-Release nicht erreichbar. Netzwerk und Leserechte prüfen.' >&2; exit 1;
    }
    python3 -I - "$work/release.json" "$channel" > "$work/asset" <<'PY'
import json, re, sys
with open(sys.argv[1], encoding="utf-8") as f:
    release = json.load(f)
tag = release["tag_name"]
if release.get("draft"):
    sys.exit("Release noch nicht veröffentlicht.")
if sys.argv[2] == "setup2":
    if tag != "v2.0.0-rc.1" or not release.get("prerelease"):
        sys.exit("Unerwartetes Setup-2-Testrelease.")
    name = "yamato-setup-2.0.0-rc.1.zip"
else:
    if release.get("prerelease") or not re.fullmatch(r"v[0-9]+\.[0-9]+\.[0-9]+", tag):
        sys.exit("Unerwartetes stabiles Release.")
    name = "yamato-hyprland-install-" + tag[1:] + ".zip"
assets = [a for a in release["assets"] if a["name"] == name and a["state"] == "uploaded"]
if len(assets) != 1:
    sys.exit("Installationsarchiv fehlt.")
asset = assets[0]
digest = asset.get("digest") or ""
if not re.fullmatch(r"sha256:[a-f0-9]{64}", digest):
    sys.exit("GitHub-Prüfsumme fehlt.")
print(int(asset["id"]), digest[7:], tag)
PY
    read -r id sha tag < "$work/asset"
    printf 'Lade Yamato %s …\n' "$tag"
    fetch application/octet-stream "assets/$id" yamato.zip
    unset key GH_TOKEN GITHUB_TOKEN
    umask "$old_mask"
    cd "$work"
    printf '%s  yamato.zip\n' "$sha" | sha256sum -c -
    python3 -I yamato.zip/Yamato-Install "$@"
)
yamato_start "$@"
