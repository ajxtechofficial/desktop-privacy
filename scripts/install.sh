#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
source "$script_dir/common.sh"

case ${1:-} in
    -h|--help) printf 'Usage: %s\nInstall Desktop Privacy for the current Cinnamon user.\n' "$0"; exit 0 ;;
    '') [[ $# == 0 ]] || die 'Unexpected argument. See --help.' ;;
    *) die 'Unexpected argument. See --help.' ;;
esac

user_paths
require_tools cinnamon gsettings python3 flock
desktop=${XDG_CURRENT_DESKTOP:-${XDG_SESSION_DESKTOP:-${DESKTOP_SESSION:-}}}
case ":${desktop,,}:" in
    *:x-cinnamon:*|*:cinnamon:*) ;;
    *) die 'Run this installer from a Cinnamon desktop session.' ;;
esac
version=$(cinnamon --version) || die 'Cannot determine the installed Cinnamon version.'
[[ $version =~ ^Cinnamon[[:space:]]+([0-9]+)\.([0-9]+) ]] || die 'Cannot parse the installed Cinnamon version.'
(( 10#${BASH_REMATCH[1]} > 6 || (10#${BASH_REMATCH[1]} == 6 && 10#${BASH_REMATCH[2]} >= 6) )) ||
    die 'Cinnamon 6.6 or newer is required.'
nemo_settings_available || die 'Compatible Nemo desktop settings are unavailable.'
[[ $(gsettings writable "$SCHEMA" "$LAYOUT_KEY") == true ]] || die 'The Nemo desktop layout is read-only.'
if [[ $(gsettings get "$SCHEMA" "$AUTOSTART_KEY") != true ]]; then
    printf 'Nemo desktop autostart is disabled. The applet will report it as unavailable.\n' >&2
fi

source_dir=$script_dir/../applet/$UUID
validate_payload_paths "$source_dir"
require_applet_owner "$source_dir"
for rel in "${PAYLOAD[@]}"; do
    [[ -s $source_dir/$rel && -r $source_dir/$rel ]] || die "Missing or unreadable payload file: $rel"
done
python3 - "$source_dir" <<'PY' || die 'Applet metadata or settings schema is invalid.'
import json
from pathlib import Path
import sys

root = Path(sys.argv[1])
try:
    metadata = json.loads((root / 'metadata.json').read_text(encoding='utf-8'))
    schema = json.loads((root / 'settings-schema.json').read_text(encoding='utf-8'))
    fields = ('name', 'description', 'version')
    types = {'toggle-shortcut': 'keybinding', 'show-status-text': 'switch',
             'notify-on-toggle': 'switch', 'restore-layout': 'generic'}
    valid = all(isinstance(metadata[field], str) and metadata[field] for field in fields)
    valid = valid and all(schema[key]['type'] == kind and 'default' in schema[key]
                          for key, kind in types.items())
    sys.exit(0 if valid else 1)
except (OSError, ValueError, TypeError, KeyError):
    sys.exit(1)
PY

mkdir -p -- "$APPLETS_DIR"
lock_applets_dir
if [[ -e $TARGET_DIR || -L $TARGET_DIR ]]; then
    validate_payload_paths "$TARGET_DIR"
    if has_payload "$TARGET_DIR"; then
        require_applet_owner "$TARGET_DIR"
    fi
fi

stage=$(mktemp -d "$APPLETS_DIR/.desktop-privacy.XXXXXXXX")
updated=()
icons_created=false
committed=false
cleanup() {
    local status=$? rel safe=true
    if ! "$committed"; then
        for rel in "${updated[@]}"; do
            if [[ -f $stage/backup/$rel ]]; then
                mv -fT -- "$stage/backup/$rel" "$TARGET_DIR/$rel" || safe=false
            else
                rm -f -- "$TARGET_DIR/$rel" || safe=false
            fi
        done
        if "$icons_created"; then
            rmdir -- "$TARGET_DIR/icons" 2>/dev/null || true
        fi
    fi
    if "$safe"; then
        rm -rf -- "$stage"
    else
        printf 'Some files could not be rolled back. Backups are in %s.\n' "$stage/backup" >&2
    fi
    exit "$status"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM HUP

mkdir -m 0755 -- "$stage/payload" "$stage/payload/icons"
for rel in "${PAYLOAD[@]}"; do
    install -m 0644 -- "$source_dir/$rel" "$stage/payload/$rel"
done

if [[ ! -d $TARGET_DIR ]]; then
    mv -nT -- "$stage/payload" "$TARGET_DIR"
    [[ ! -d $stage/payload ]] || die 'The applet directory appeared during installation. Retry the installer.'
else
    mkdir -p -- "$stage/backup/icons"
    for rel in "${PAYLOAD[@]}"; do
        if [[ -f $TARGET_DIR/$rel ]]; then
            cp -p -- "$TARGET_DIR/$rel" "$stage/backup/$rel"
        fi
    done
    if [[ ! -d $TARGET_DIR/icons ]]; then
        mkdir -m 0755 -- "$TARGET_DIR/icons"
        icons_created=true
    fi
    for rel in "${PAYLOAD[@]}"; do
        updated+=("$rel")
        mv -fT -- "$stage/payload/$rel" "$TARGET_DIR/$rel"
    done
fi
committed=true

printf 'Installed Desktop Privacy to %s\n' "$TARGET_DIR"
printf 'Open Menu → Preferences → Applets, select Desktop Privacy, and click Add (+).\n'
printf 'After an update, remove and re-add the applet to load the new code.\n'
