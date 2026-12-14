#!/usr/bin/env bash
set -euo pipefail

project=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
source "$project/scripts/common.sh"
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT

export HOME="$scratch/test home"
export XDG_CONFIG_HOME="$HOME/custom config"
export XDG_CURRENT_DESKTOP=X-Cinnamon
export GSETTINGS_BACKEND=keyfile
user_paths

install_script=$project/scripts/install.sh
uninstall_script=$project/scripts/uninstall.sh
current_config=${CONFIG_DIRS[0]}/$UUID.json
legacy_config=${CONFIG_DIRS[1]}/$UUID.json

expect_failure() {
    if "$@" >"$scratch/error" 2>&1; then
        die 'A command unexpectedly succeeded in the lifecycle test.'
    fi
}

desktop_snapshot() {
    python3 - "$HOME/Desktop" <<'PY'
import hashlib
from pathlib import Path
import sys

root = Path(sys.argv[1])
for path in sorted(root.rglob('*')):
    metadata = path.lstat()
    content = (str(path.readlink()) if path.is_symlink() else
               hashlib.sha256(path.read_bytes()).hexdigest() if path.is_file() else '')
    print(path.relative_to(root), metadata.st_ino, metadata.st_mode, metadata.st_mtime_ns, content)
PY
}

mkdir -p -- "$HOME/Desktop/test folder" "${CONFIG_DIRS[@]}" "$XDG_CONFIG_HOME"
printf 'Synthetic fixture text\n' > "$HOME/Desktop/test folder/example.txt"
ln -s -- 'test folder/example.txt' "$HOME/Desktop/example link"
desktop_snapshot > "$scratch/original-desktop"

gsettings set "$SCHEMA" "$LAYOUT_KEY" "'false::true'"
cjs -I "$project/applet/$UUID" -c '
    const visibility = new imports.visibility.DesktopVisibility();
    visibility.toggle(null, () => {});
    visibility.destroy();
'
[[ $(gsettings get "$SCHEMA" "$LAYOUT_KEY") == "'false::false'" ]]
cjs -I "$project/applet/$UUID" -c '
    const visibility = new imports.visibility.DesktopVisibility();
    visibility.toggle("false::true", () => {});
    visibility.destroy();
'
[[ $(gsettings get "$SCHEMA" "$LAYOUT_KEY") == "'false::true'" ]]

printf '%s\n' '{"restore-layout":{"value":"true::true"}}' > "$current_config"
printf '%s\n' '{"restore-layout":{"value":"false::true"}}' > "$legacy_config"
cp -- "$current_config" "$scratch/original-config"
cp -- "$legacy_config" "$scratch/legacy-config"
printf 'Unrelated preference\n' > "${CONFIG_DIRS[0]}/keep.txt"
printf 'Unrelated JSON\n' > "${CONFIG_DIRS[1]}/123.json"
neighbor_dir=${CONFIG_DIRS[0]%/*}/another-applet@example
mkdir -- "$neighbor_dir"
printf 'Another applet preference\n' > "$neighbor_dir/another-applet@example.json"

expect_failure env XDG_CURRENT_DESKTOP=GNOME "$install_script"
grep -Fq 'Cinnamon desktop session' "$scratch/error"
[[ ! -e $TARGET_DIR ]]
"$install_script" >/dev/null
for rel in "${PAYLOAD[@]}"; do
    cmp -- "$project/applet/$UUID/$rel" "$TARGET_DIR/$rel"
done

printf 'Unrelated file in applet directory\n' > "$TARGET_DIR/keep.txt"
printf '// A previous version fixture\n' > "$TARGET_DIR/applet.js"
cp -- "$TARGET_DIR/applet.js" "$scratch/previous-applet"
mkdir -p -- "$scratch/bin"
export TEST_REAL_MV
TEST_REAL_MV=$(command -v mv)
cat > "$scratch/bin/mv" <<'MOCK'
#!/usr/bin/env bash
for arg in "$@"; do
    [[ $arg != */payload/visibility.js ]] || exit 1
done
exec "$TEST_REAL_MV" "$@"
MOCK
chmod +x "$scratch/bin/mv"
expect_failure env PATH="$scratch/bin:$PATH" "$install_script"
cmp -- "$scratch/previous-applet" "$TARGET_DIR/applet.js"
cmp -- "$project/applet/$UUID/visibility.js" "$TARGET_DIR/visibility.js"

"$install_script" >/dev/null
cmp -- "$project/applet/$UUID/applet.js" "$TARGET_DIR/applet.js"
cmp -- "$current_config" "$scratch/original-config"
cmp -- "$legacy_config" "$scratch/legacy-config"
[[ -f $TARGET_DIR/keep.txt ]]
[[ -z $(find "$APPLETS_DIR" -maxdepth 1 -name '.desktop-privacy.*' -print) ]]

gsettings set "$SCHEMA" "$LAYOUT_KEY" "'false::false'"
gsettings set org.cinnamon enabled-applets "['panel1:right:0:$UUID:10']"
expect_failure "$uninstall_script"
grep -Fq 'still active' "$scratch/error"
[[ -f $TARGET_DIR/applet.js ]]
gsettings set org.cinnamon enabled-applets "['panel1:right:0:!$UUID:10']"
expect_failure "$uninstall_script" --purge
grep -Fq 'still active' "$scratch/error"
gsettings set org.cinnamon enabled-applets '[]'

"$uninstall_script" >/dev/null
[[ $(gsettings get "$SCHEMA" "$LAYOUT_KEY") == "'false::false'" ]]
cmp -- "$current_config" "$scratch/original-config"
cmp -- "$legacy_config" "$scratch/legacy-config"
[[ -f $TARGET_DIR/keep.txt && ! -e $TARGET_DIR/metadata.json ]]
"$uninstall_script" >/dev/null
gsettings set org.cinnamon enabled-applets "['panel1:right:0:$UUID:10']"
expect_failure "$uninstall_script" --purge
grep -Fq 'still active' "$scratch/error"
cmp -- "$current_config" "$scratch/original-config"
gsettings set org.cinnamon enabled-applets '[]'

"$install_script" >/dev/null
cmp -- "$current_config" "$scratch/original-config"
cmp -- "$legacy_config" "$scratch/legacy-config"

mv -- "$current_config" "$scratch/saved-config"
ln -s -- "$HOME/Desktop/test folder/example.txt" "$current_config"
expect_failure "$uninstall_script" --purge
grep -Fq 'Unexpected configuration file type' "$scratch/error"
[[ -L $current_config && -f $TARGET_DIR/applet.js ]]
cmp -- "$legacy_config" "$scratch/legacy-config"
rm -- "$current_config"
mv -- "$scratch/saved-config" "$current_config"

spices_dir=${CONFIG_DIRS[0]%/*}
mv -- "$spices_dir" "$scratch/redirected-spices"
ln -s -- "$scratch/redirected-spices" "$spices_dir"
expect_failure "$uninstall_script" --purge
grep -Fq 'Unexpected configuration directory type' "$scratch/error"
cmp -- "$current_config" "$scratch/original-config"
rm -- "$spices_dir"
mv -- "$scratch/redirected-spices" "$spices_dir"

"$uninstall_script" --purge >/dev/null
[[ $(gsettings get "$SCHEMA" "$LAYOUT_KEY") == "'false::false'" ]]
[[ ! -e $current_config && ! -e $legacy_config && ! -e $TARGET_DIR/applet.js ]]
grep -Fxq 'Unrelated preference' "${CONFIG_DIRS[0]}/keep.txt"
grep -Fxq 'Unrelated JSON' "${CONFIG_DIRS[1]}/123.json"
grep -Fxq 'Another applet preference' "$neighbor_dir/another-applet@example.json"

cp -- "$scratch/original-config" "$current_config"
cp -- "$scratch/legacy-config" "$legacy_config"
"$uninstall_script" --restore-icons --purge-config >/dev/null
[[ $(gsettings get "$SCHEMA" "$LAYOUT_KEY") == "'true::true'" ]]
[[ ! -e $current_config && ! -e $legacy_config && -f ${CONFIG_DIRS[0]}/keep.txt ]]

gsettings set "$SCHEMA" "$LAYOUT_KEY" "'false::false'"
"$uninstall_script" --restore-icons >/dev/null
[[ $(gsettings get "$SCHEMA" "$LAYOUT_KEY") == "'true::false'" ]]

gsettings set "$SCHEMA" "$LAYOUT_KEY" "'future-layout'"
expect_failure "$uninstall_script" --restore-icons
grep -Fq 'unrecognized' "$scratch/error"
[[ $(gsettings get "$SCHEMA" "$LAYOUT_KEY") == "'future-layout'" ]]

cp -- "$scratch/legacy-config" "$legacy_config"
printf '%s\n' '{"restore-layout":{"value":""}}' > "$current_config"
gsettings set "$SCHEMA" "$LAYOUT_KEY" "'false::false'"
"$uninstall_script" --restore-icons >/dev/null
[[ $(gsettings get "$SCHEMA" "$LAYOUT_KEY") == "'true::false'" ]]
rm -- "$current_config"
gsettings set "$SCHEMA" "$LAYOUT_KEY" "'false::false'"
"$uninstall_script" --restore-icons >/dev/null
[[ $(gsettings get "$SCHEMA" "$LAYOUT_KEY") == "'false::true'" ]]

printf '{"uuid":"someone-else@example"}\n' > "$TARGET_DIR/metadata.json"
expect_failure "$install_script"
expect_failure "$uninstall_script"
grep -Fq 'someone-else@example' "$TARGET_DIR/metadata.json"
rm -- "$TARGET_DIR/metadata.json"
ln -s -- "$HOME/Desktop/test folder/example.txt" "$TARGET_DIR/applet.js"
expect_failure "$install_script"
expect_failure "$uninstall_script"
[[ -L $TARGET_DIR/applet.js ]]

desktop_snapshot > "$scratch/final-desktop"
cmp -- "$scratch/original-desktop" "$scratch/final-desktop"
printf 'Installer and uninstaller tests passed (isolated home, GSettings keyfile and synthetic Desktop).\n'
