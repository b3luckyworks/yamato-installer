#!/usr/bin/env bash
# Yamato · the whole launcher must have arrived before any work starts.
yamato_start() (
    set +x
    set -euo pipefail
    local tool work key id sha tag old_mask endpoint=latest auth=auto
    export -n key
    local base=https://api.github.com/repos/b3luckyworks/yamato-hyprland/releases
    if [[ ${1:-} == --setup-2 ]]; then
        # Compatibility with the original Setup 2 preview command.
        shift
    fi
    case "${1:-}" in
        --qr) auth=qr; shift;;
        --token) auth=token; shift;;
    esac
    case "${1:-}" in
        --help|-h)
            printf '%s\n' 'Yamato 2.0.1 · Arch Linux' '--qr       Anmeldung per Handy erzwingen (vor den Installationsoptionen)' '--token    Token verdeckt eingeben (vor den Installationsoptionen)' '--setup-2  Kompatibilitätsoption für Setup 2.0 (als erstes Argument)' '--preview-only  2.0-Menü ohne Änderungen ansehen' '--check    Paketvorschau' '--live     offizielles x86_64-Livemedium' '--current  vorhandenes Arch / Arch Linux ARM' '--menu     Terminalmenü' '--target /mnt   Eingehängtes Ziel nach archinstall einrichten' '--theme ID  Startdesign auswählen' '--gdm      zusätzlich GDM einrichten' '--sddm     SDDM mit Yamato und Hyprland (uwsm-managed)' '--sddm-only  SDDM und Theme Manager einrichten, inkl. Systemupdate' '--p1       ThinkPad-P1-Profil erzwingen' '--profile p1  P1-Profil (125 % intern)' '--radeon   externe Radeon vorbereiten'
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
    if [[ $auth == auto ]] && command -v gh >/dev/null && key=$(gh auth token --hostname github.com 2>/dev/null) && [[ -n "$key" ]]; then
        echo 'Verwende die vorhandene GitHub-Anmeldung.'
    elif [[ $auth != token ]]; then
        key=$(python3 -I - <<'YAMATO_DEVICE'
# Device flow for the private GitHub App. Only the public client ID ships.
import json, re, sys, time, urllib.parse, urllib.request

CLIENT = "Iv23liYT6epFpOn9ZiIl"
URL = "https://github.com/login/device"
# Pre-encoded public URL (QR version 3, ECC M). No login data in the QR.
QR = """1fd2e47f 10492141 1756885d 17483c5d 174a345d 1056dd41 1fd5557f
28300 1466b525 15361be3 1fefd37d c0e7598 15cc161 130ec363 bfb2af1
8938360 1964b1c1 d351267 1af1da19 3a7550 1ee2d1fa 1cc51d 1fd62151
104d9313 174ab3f8 1745bb9e 1753ec93 104fe538 1fd87119""".split()

def draw():
    rows = [0]*4 + [int(row,16) for row in QR] + [0]*5
    for top, bottom in zip(rows[::2], rows[1::2]):
        line = ''.join(" ▀▄█"[((top >> x)&1) + 2*((bottom >> x)&1)] for x in range(28,-1,-1))
        print("\033[30;107m    "+line+"    \033[0m", file=sys.stderr)

class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *args):
        return None

def post(path, **params):
    data = urllib.parse.urlencode(dict(client_id=CLIENT, **params)).encode()
    req = urllib.request.Request("https://github.com/login/"+path, data, {"Accept":"application/json"})
    with urllib.request.build_opener(NoRedirect).open(req, timeout=20) as response:
        return json.loads(response.read(16384))

def login():
    info = post("device/code")
    code = info["user_code"]
    if info["verification_uri"] != URL or not re.fullmatch("[A-Z0-9]{4}-[A-Z0-9]{4}", code):
        raise ValueError()
    end = time.monotonic() + min(900, int(info["expires_in"]))
    delay = max(5, int(info.get("interval", 5)))
    draw()
    print(URL, "· Code:", code, file=sys.stderr)
    print("Nur „Yamato Setup b3luckyworks“ bestätigen. Abbruch: Strg+C", file=sys.stderr, flush=True)
    while time.monotonic() + delay < end:
        time.sleep(delay)
        if time.monotonic() >= end:
            break
        reply = post("oauth/access_token", device_code=info["device_code"],
                     grant_type="urn:ietf:params:oauth:grant-type:device_code")
        error = reply.get("error")
        if error == "authorization_pending":
            continue
        if error == "slow_down":
            delay = max(delay+5, int(reply.get("interval",0)))
            continue
        if error == "access_denied":
            sys.exit("GitHub-Freigabe abgelehnt. Abbruch.")
        if error == "expired_token":
            break
        if error or str(reply.get("token_type")).lower() != "bearer":
            raise ValueError()
        return reply["access_token"]
    sys.exit("GitHub-Code abgelaufen. Starter erneut aufrufen.")

if __name__ == "__main__":
    try:
        print(login())
    except KeyboardInterrupt:
        sys.exit("Anmeldung abgebrochen.")
    except Exception:
        sys.exit("GitHub-Geräteanmeldung fehlgeschlagen. Netzwerk prüfen oder --token verwenden.")
YAMATO_DEVICE
        ) || exit 1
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
        echo 'GitHub-Release nicht erreichbar. Netzwerk und Leserechte prüfen. Für eine neue Anmeldung --qr voranstellen.' >&2; exit 1;
    }
    python3 -I - "$work/release.json" > "$work/asset" <<'PY'
import json, re, sys
with open(sys.argv[1], encoding="utf-8") as f:
    release = json.load(f)
tag = release["tag_name"]
if release.get("draft"):
    sys.exit("Release noch nicht veröffentlicht.")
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
