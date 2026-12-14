#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
source "$script_dir/common.sh"
project=$(cd -- "$script_dir/.." && pwd -P)

if [[ ${1:-} == --logs && $# == 1 ]]; then
    require_tools journalctl
    if ! journalctl --user -b -q --no-pager -n 30 _COMM=cinnamon \
        --grep='desktop-privacy@ajxtech|Desktop Privacy'; then
        printf 'No applet-matching Cinnamon journal entries were visible.\n'
    fi
    exit 0
fi
case ${1:-} in
    -h|--help) printf 'Usage: %s [--logs]\nRun isolated tests or inspect applet-specific Cinnamon logs.\n' "$0"; exit 0 ;;
    '') [[ $# == 0 ]] || die 'Unexpected argument. See --help.' ;;
    *) die 'Unexpected argument. See --help.' ;;
esac

# Message assertions use the English fallback even if a user catalog is installed.
export LC_ALL=C LANGUAGE=C
require_tools cjs python3 git gsettings
applet_dir=$project/applet/$UUID
validate_payload_paths "$applet_dir"
require_applet_owner "$applet_dir"

for script in "$script_dir"/*.sh "$project/tests"/*.sh; do
    bash -n "$script"
    if [[ $script != "$script_dir/common.sh" && ! -x $script ]]; then
        die "Script is not executable: $script"
    fi
done

python3 - "$applet_dir" "$UUID" <<'PY'
import json
from pathlib import Path
import struct
import sys
from xml.etree import ElementTree

root = Path(sys.argv[1])
uuid = sys.argv[2]
metadata = json.loads((root / 'metadata.json').read_text(encoding='utf-8'))
assert metadata['uuid'] == uuid == root.name
assert metadata['name'] == 'Desktop Privacy' and metadata['author'] == 'Asad Bilal'
assert metadata['contributors'] == metadata['author']
assert metadata['version'] == '1.0.0' and metadata['max-instances'] == 1
assert metadata['cinnamon-version'] == ['6.6']
assert not {'icon', 'dangerous', 'last-edited'} & metadata.keys()
assert all(str(value).isascii() for value in metadata.values())

schema = json.loads((root / 'settings-schema.json').read_text(encoding='utf-8'))
expected = {'toggle-shortcut': ('keybinding', ''), 'show-status-text': ('switch', False),
            'notify-on-toggle': ('switch', False), 'restore-layout': ('generic', '')}
assert schema.keys() == expected.keys()
for name, (kind, default) in expected.items():
    entry = schema[name]
    assert entry['type'] == kind
    assert type(entry['default']) is type(default) and entry['default'] == default
    if kind != 'generic':
        assert entry['description']

for state in ('visible', 'hidden', 'unavailable'):
    svg = ElementTree.parse(root / f'icons/{state}-symbolic.svg').getroot()
    assert svg.tag == '{http://www.w3.org/2000/svg}svg' and svg.attrib['viewBox'] == '0 0 16 16'
header = (root / 'icon.png').read_bytes()[:24]
assert header[:8] == b'\x89PNG\r\n\x1a\n' and header[12:16] == b'IHDR'
width, height = struct.unpack('>II', header[16:24])
assert width == height and width > 0
print('Metadata, settings schema, and icon structure checks passed.')
PY

GSETTINGS_BACKEND=memory cjs -I "$applet_dir" "$project/tests/visibility.js"
# Standalone CJS otherwise finds system Clutter instead of Cinnamon's Muffin fork.
for muffin_dir in /usr/lib*/muffin /usr/lib/*/muffin; do
    [[ ! -f $muffin_dir/Clutter-0.typelib ]] || break
done
[[ -f $muffin_dir/Clutter-0.typelib ]] || die 'The Muffin Clutter typelib is required for controller tests.'
GI_TYPELIB_PATH="$muffin_dir${GI_TYPELIB_PATH:+:$GI_TYPELIB_PATH}" \
    LD_LIBRARY_PATH="$muffin_dir${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" \
    GSETTINGS_BACKEND=memory cjs -I /usr/share/cinnamon/js -I "$applet_dir" "$project/tests/applet.js" "$applet_dir"
GSETTINGS_BACKEND=memory cjs -I /usr/share/cinnamon/js -c '
    const {requireModule} = imports.misc.fileUtils;
    const {DesktopVisibility} = requireModule("./visibility", ARGV[0], {}, "applet");
    const settings = new DesktopVisibility();
    if (settings.read().visible === null)
        throw new Error("Cinnamon loader could not initialize the visibility module");
    settings.destroy();
    print("Cinnamon module loader check passed.");
' "$applet_dir"
"$project/tests/lifecycle.sh"

if git -C "$project" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    git -C "$project" diff --check
    git -C "$project" diff --cached --check
    printf 'Git whitespace checks passed.\n'
else
    printf 'Git whitespace check requires an initialized worktree.\n'
fi
