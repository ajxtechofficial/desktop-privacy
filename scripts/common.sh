#!/usr/bin/env bash

UUID=desktop-privacy@ajxtech
SCHEMA=org.nemo.desktop
LAYOUT_KEY=desktop-layout
AUTOSTART_KEY=show-desktop-icons
PAYLOAD=(applet.js visibility.js settings-schema.json icon.png icons/visible-symbolic.svg
    icons/hidden-symbolic.svg icons/unavailable-symbolic.svg metadata.json)

die() {
    printf 'Desktop Privacy: %s\n' "$*" >&2
    exit 1
}

require_tools() {
    local tool
    for tool in "$@"; do
        command -v "$tool" >/dev/null || die "Required command unavailable: $tool"
    done
}

user_paths() {
    [[ $EUID != 0 ]] || die 'Run as your desktop user without sudo.'
    [[ ${HOME:-} == /* && $HOME != / ]] || die 'A valid user home directory is required.'
    APPLETS_DIR=$HOME/.local/share/cinnamon/applets
    TARGET_DIR=$APPLETS_DIR/$UUID
    local config_home=${XDG_CONFIG_HOME:-}
    [[ $config_home == /* ]] || config_home=$HOME/.config
    CONFIG_DIRS=("$config_home/cinnamon/spices/$UUID" "$HOME/.cinnamon/configs/$UUID")
}

lock_applets_dir() {
    exec {applets_lock}<"$APPLETS_DIR"
    flock -x "$applets_lock"
}

nemo_settings_available() {
    [[ $(gsettings range "$SCHEMA" "$LAYOUT_KEY" 2>/dev/null) == 'type s' &&
       $(gsettings range "$SCHEMA" "$AUTOSTART_KEY" 2>/dev/null) == 'type b' ]]
}

validate_payload_paths() {
    local location=$1 rel
    [[ ! -L $location && -d $location && ! -L $location/icons &&
       ( ! -e $location/icons || -d $location/icons ) ]] ||
        die "Expected a regular applet directory at $location."
    for rel in "${PAYLOAD[@]}"; do
        if [[ -L $location/$rel || ( -e $location/$rel && ! -f $location/$rel ) ]]; then
            die "Unexpected file type at $location/$rel."
        fi
    done
}

has_payload() {
    local location=$1 rel
    for rel in "${PAYLOAD[@]}"; do
        [[ ! -e $location/$rel && ! -L $location/$rel ]] || return 0
    done
    return 1
}

require_applet_owner() {
    local location=$1
    [[ -f $location/metadata.json ]] || die "Cannot establish applet ownership at $location."
    python3 - "$location/metadata.json" "$UUID" <<'PY' || die "Cannot establish applet ownership at $location."
import json
import sys

try:
    with open(sys.argv[1], encoding='utf-8') as stream:
        data = json.load(stream)
    sys.exit(0 if isinstance(data, dict) and data.get('uuid') == sys.argv[2] else 1)
except (OSError, ValueError):
    sys.exit(1)
PY
}

restore_icons() {
    require_tools gsettings
    nemo_settings_available || die 'Nemo desktop settings are unavailable.'
    [[ $(gsettings get "$SCHEMA" "$AUTOSTART_KEY") == true ]] ||
        die 'Nemo desktop autostart is disabled. Enable it before restoring icons.'
    local current preferred
    current=$(gsettings get "$SCHEMA" "$LAYOUT_KEY")
    case $current in
        "'true::false'"|"'true::true'"|"'false::true'")
            printf 'Nemo already has a visible desktop layout.\n'
            return
            ;;
        "'false::false'") ;;
        *) die 'The Nemo desktop layout is unrecognized.' ;;
    esac
    [[ $(gsettings writable "$SCHEMA" "$LAYOUT_KEY") == true ]] ||
        die 'The Nemo desktop layout is read-only.'

    preferred=$(python3 - "$UUID" "${CONFIG_DIRS[@]}" <<'PY'
import json
from pathlib import Path
import sys

visible = {'true::false', 'true::true', 'false::true'}
preferred = 'true::false'
for name in sys.argv[2:]:
    directory = Path(name)
    config = directory / (sys.argv[1] + '.json')
    if directory.is_symlink() or config.is_symlink():
        break
    try:
        layout = json.loads(config.read_text(encoding='utf-8'))['restore-layout']['value']
        if isinstance(layout, str) and layout in visible:
            preferred = layout
    except FileNotFoundError:
        continue
    except (OSError, ValueError, TypeError, KeyError):
        pass
    # Cinnamon uses the legacy file only if the current file is absent.
    break
print(preferred)
PY
)
    gsettings set "$SCHEMA" "$LAYOUT_KEY" "'$preferred'" || die 'Could not restore desktop icons.'
    [[ $(gsettings get "$SCHEMA" "$LAYOUT_KEY") == "'$preferred'" ]] ||
        die 'Nemo did not confirm the restored desktop layout.'
    printf 'Desktop icon layout restored to %s.\n' "$preferred"
}
