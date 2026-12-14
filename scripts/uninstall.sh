#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
source "$script_dir/common.sh"

restore=false
purge=false
for option in "$@"; do
    case $option in
        --restore-icons) restore=true ;;
        --purge|--purge-config) purge=true ;;
        -h|--help)
            printf 'Usage: %s [--restore-icons] [--purge]\n' "$0"
            printf 'Remove Desktop Privacy from the panel in Cinnamon Applets settings first.\n'
            printf 'Use --purge to also remove Desktop Privacy preferences (--purge-config is an alias).\n'
            exit 0
            ;;
        *) die 'Unexpected argument. See --help.' ;;
    esac
done

user_paths
require_tools python3 flock
installed=false
if [[ -d $APPLETS_DIR ]]; then
    lock_applets_dir
    if [[ -e $TARGET_DIR || -L $TARGET_DIR ]]; then
        validate_payload_paths "$TARGET_DIR"
    fi
    if has_payload "$TARGET_DIR"; then
        require_applet_owner "$TARGET_DIR"
        installed=true
    fi
fi

if "$installed" || "$purge"; then
    if enabled=$(gsettings get org.cinnamon enabled-applets 2>/dev/null); then
        [[ $enabled != *":$UUID:"* && $enabled != *":!$UUID:"* ]] ||
            die 'Desktop Privacy is still active. Remove it from the Cinnamon panel, then run this command again.'
    else
        printf 'Cinnamon panel state is unavailable. Remove Desktop Privacy from the panel if present.\n' >&2
    fi
fi

if "$purge"; then
    for directory in "${CONFIG_DIRS[@]}"; do
        for component in "${directory%/*/*}" "${directory%/*}" "$directory"; do
            [[ ! -L $component && ( ! -e $component || -d $component ) ]] ||
                die "Unexpected configuration directory type: $component"
        done
        path=$directory/$UUID.json
        [[ ! -L $path && ( ! -e $path || -f $path ) ]] ||
            die "Unexpected configuration file type: $path"
    done
fi
if "$restore"; then
    restore_icons
fi

if "$installed"; then
    for rel in "${PAYLOAD[@]}"; do
        rm -f -- "$TARGET_DIR/$rel"
    done
    rmdir -- "$TARGET_DIR/icons" "$TARGET_DIR" 2>/dev/null || true
    printf 'Removed Desktop Privacy applet files.\n'
else
    printf 'No Desktop Privacy applet files were found.\n'
fi

if "$purge"; then
    for directory in "${CONFIG_DIRS[@]}"; do
        rm -f -- "$directory/$UUID.json"
        rmdir -- "$directory" 2>/dev/null || true
    done
    printf 'Removed Desktop Privacy preferences.\n'
else
    printf 'Desktop Privacy preferences were preserved.\n'
fi
if ! "$restore"; then
    printf 'To show icons again, run: gsettings set org.nemo.desktop desktop-layout "\x27true::false\x27"\n'
fi
