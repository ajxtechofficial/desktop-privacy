#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
source "$script_dir/common.sh"
project=$(cd -- "$script_dir/.." && pwd -P)

case ${1:-} in
    -h|--help) printf 'Usage: %s\nBuild and verify an installable Desktop Privacy ZIP.\n' "$0"; exit 0 ;;
    '') [[ $# == 0 ]] || die 'Unexpected argument. See --help.' ;;
    *) die 'Unexpected argument. See --help.' ;;
esac

require_tools python3
applet=$project/applet/$UUID
validate_payload_paths "$applet"
require_applet_owner "$applet"

python3 - "$project" "$UUID" "${PAYLOAD[@]}" <<'PY'
import hashlib
import json
from pathlib import Path
import re
import stat
import sys
import tempfile
import zipfile

root = Path(sys.argv[1])
applet = Path('applet') / sys.argv[2]
metadata = json.loads((root / applet / 'metadata.json').read_text(encoding='utf-8'))
version = metadata['version']
if not isinstance(version, str) or not re.fullmatch(r'[0-9]+\.[0-9]+\.[0-9]+', version):
    raise SystemExit('The metadata must specify a numeric major.minor.patch version.')

name = f'desktop-privacy-{version}'
output = root / 'dist'
output.mkdir(exist_ok=True)
archive_path = output / f'{name}.zip'
checksum_path = output / f'{name}.zip.sha256'

paths = [Path('README.md'), Path('CHANGELOG.md'), Path('LICENSE')]
paths += [Path('docs') / doc for doc in ('ARCHITECTURE.md', 'RELEASING.md', 'TESTING.md')]
paths += [Path('scripts') / script for script in ('common.sh', 'install.sh', 'uninstall.sh', 'verify.sh', 'package.sh')]
paths += [Path('tests') / test for test in ('applet.js', 'visibility.js', 'lifecycle.sh')]
paths += [applet / 'po' / f'{sys.argv[2]}.pot']
paths += [applet / filename for filename in sys.argv[3:]]

entries = {}
for rel in sorted(paths):
    source = root / rel
    mode = source.lstat().st_mode
    if not stat.S_ISREG(mode):
        raise SystemExit(f'Package input is not a regular file: {rel}')
    contents = source.read_bytes()
    if not contents:
        raise SystemExit(f'Package input is empty: {rel}')
    name_in_zip = f'{name}/{rel.as_posix()}'
    permissions = 0o755 if mode & stat.S_IXUSR else 0o644
    entries[name_in_zip] = (contents, stat.S_IFREG | permissions)

with tempfile.TemporaryDirectory(prefix='.package-', dir=output) as folder:
    staged_zip = Path(folder) / archive_path.name
    with zipfile.ZipFile(staged_zip, 'w') as archive:
        for name_in_zip, (contents, mode) in entries.items():
            item = zipfile.ZipInfo(name_in_zip)
            item.create_system = 3
            item.external_attr = mode << 16
            archive.writestr(item, contents, compress_type=zipfile.ZIP_DEFLATED)

    with zipfile.ZipFile(staged_zip) as archive:
        if archive.testzip() is not None or archive.namelist() != list(entries):
            raise SystemExit('ZIP inventory or integrity check failed.')
        for name_in_zip, (contents, mode) in entries.items():
            if archive.read(name_in_zip) != contents or archive.getinfo(name_in_zip).external_attr >> 16 != mode:
                raise SystemExit(f'ZIP contents or permissions differ for {name_in_zip}.')

    digest = hashlib.sha256(staged_zip.read_bytes()).hexdigest()
    staged_checksum = Path(folder) / checksum_path.name
    staged_checksum.write_text(f'{digest}  {archive_path.name}\n', encoding='utf-8')
    staged_zip.replace(archive_path)
    staged_checksum.replace(checksum_path)

print(f'Verified {len(entries)} package files in {archive_path}')
print(f'Wrote {checksum_path}')
PY
