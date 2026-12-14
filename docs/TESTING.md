# Testing

## Running the checks

From a source checkout, CI runs ESLint 9.39.5 on the applet and JavaScript tests, ShellCheck on Bash, and the isolated suite with distribution Cinnamon, CJS, Muffin and Nemo packages. It compares the translation template with Cinnamon’s extractor, tests an extracted ZIP and checks that rebuilding produces identical bytes. To run the JavaScript lint locally, use `npx --yes eslint@9.39.5 applet tests --max-warnings=0`. Lint tools are development dependencies.

The controller tests load Muffin’s Clutter typelib, simulate input dispatch, and check that Space, Return, keypad Enter, Menu and Shift+F10 are handled and Tab propagates. They also inject preference-write, binding, subscription and teardown failures. The lifecycle suite uses a temporary home and reads layout changes across separate processes with Gio’s keyfile backend.

## Automated results

The table records checks on the published 1.0.0 release. Run `./scripts/verify.sh` from the project root on Linux Mint Cinnamon. It uses the installed Nemo schema with isolated backends. It requires CJS, Python 3, Git and the tools used by the installer.

| Check | Result on Linux Mint 22.3, Cinnamon 6.6.9, Nemo 6.6.3 |
| --- | --- |
| CJS syntax and Gio settings integration | Passed with CJS 115.1 and the in-memory GSettings backend. Exercised all supported layouts, repeated toggles, external changes, fallback restoration, missing schema, malformed values and removal. Simulated locked, rejected and unconfirmed writes were reported correctly. |
| Applet controller | Passed with mocked Cinnamon UI, preference and shortcut APIs, Cinnamon’s actual constructor parameter parser, and real in-memory Gio. Covered applet construction, status-row and action focus, initial state, exact tooltips, icons, menu actions, keyboard activation, notification opt-in, conflict feedback, cleanup and restoration by a new instance. The shortcut regression supplies repeat flags through Clutter’s current-event accessor during both normal and modal shortcut dispatch. It checks the layout and notification count throughout a sustained hold and verifies that rapid separate presses each toggle immediately. Reset regression coverage verifies that a reset disables shortcut and notification use, returns to icon-only mode, and clears the remembered layout without changing the current Nemo layout. |
| Native settings reset backend | Passed using Cinnamon 6.6.9’s `JSONSettingsHandler.reset_to_defaults()` on a temporary configuration file with all four preferences customized. The handler saved the schema defaults and issued its applet update callback. |
| Installation and removal | Passed with the keyfile GSettings backend and an isolated home. Covered unsupported-session refusal, initial install, rollback after forced update failure, repeated install and uninstall, active panel entry refusal, preference preservation through reinstall, both purge spellings and opt-in restoration. Purge deleted the applet’s current and legacy settings while preserving unrelated configuration files. Tests also covered foreign metadata and symlink refusal. |
| Desktop fixtures | Passed. The synthetic Desktop tree matched before and after the lifecycle test. The comparison used relative names, file modes, inode IDs, modification times, file hashes and symlink targets. The applet’s visibility tests exercised only the settings backend. |
| Static checks | Passed for CJS evaluation, JavaScript syntax checks, metadata and native settings JSON, SVG and square PNG structure, Bash syntax, executable entry points and Git whitespace. |
| Release archive | Passed. The 1.0.0 ZIP contains the 22 expected files with verified bytes and executable permissions. `sha256sum -c`, `unzip -t`, and the verification suite from the extracted copy passed. |
| Cinnamon logs | The sandbox journal query exposed no accessible applet records. The live Looking Glass startup result is recorded below. |

## Live acceptance results

On 2026-12-08, Asad Bilal confirmed that Desktop Privacy loaded on the panel in Linux Mint 22.3 with Cinnamon 6.6.9. He confirmed that the panel icon worked, desktop icons could be hidden and restored, visibility status text and icon-only mode worked, and the settings interface opened. The display type and Nemo version were recorded in the development audit. The live report confirmed the Mint and Cinnamon versions.

Asad Bilal also confirmed that normal uninstall and reinstall preserved preferences. Complete uninstall with `--purge` removed the previous preferences, and a fresh install afterward loaded the defaults. The applet continued to work after reinstallation.

The owner subsequently reported four more live passes. The native **Reset to defaults** action worked, uninstallation with `--restore-icons` succeeded, reinstallation after restoring icons succeeded, and an in-place update succeeded while the applet remained active.

The owner confirmed toggling with a shortcut tap, optional notifications, right-click menu actions, light and dark themes, panel resizing, and visibility persistence and restoration after restarting Cinnamon. Subsequent live testing found rapid toggling while the configured shortcut was held. External changes to each of Nemo’s four desktop layouts correctly updated the applet’s global visibility status.

| Configured layout | Nemo value | Global applet status |
| --- | --- | --- |
| Primary display | `true::false` | Visible |
| All displays | `true::true` | Visible |
| Other displays | `false::true` | Visible |
| No displays | `false::false` | Hidden |

Actual icon placement and hide/restore behavior with multiple connected displays remain unverified.

In the follow-up live run, the owner confirmed repeated visibility toggling, accurate hover tooltips, and preservation of the wallpaper, open applications, and desktop files. Visibility persisted across logout and login, and the applet worked on a vertical panel. The shortcut retest confirmed that holding the shortcut no longer causes repeated toggles or floods notifications, and that the shortcut can be reassigned and disabled.

The owner confirmed these additional live checks:

| Check | Result |
| --- | --- |
| Native menu entries | **About** and **Remove** were present. |
| Panel removal and re-addition | Desktop icons stayed hidden across removal and re-addition. |
| Shortcut cleanup | The configured shortcut stopped changing visibility after removal. |
| Shortcut conflicts | An existing shortcut assignment was detected as a conflict. |
| Symbolic icon sizing | The panel’s separate symbolic icon sizing worked. |
| Reset fallback | The first restore after resetting preferences used the primary monitor. |
| Nemo process lifetime | Nemo desktop retained PID `35341` throughout the check. |
| Disabled Nemo autostart | The warning icon and explanatory tooltip appeared. |
| Nemo autostart recovery | The applet returned to normal operation after autostart was re-enabled. |

The owner reported startup without applet errors. Cinnamon Looking Glass recorded:

```text
Loaded applet desktop-privacy@ajxtech in 13 ms
```

The original build appeared in Applets but failed to load on the panel with `Unrecognized parameter "can_focus"` in Looking Glass. The regression test reproduces that error with the original code and passes after the fix.

## Unverified compatibility

| Area | Outstanding live verification |
| --- | --- |
| Panel keyboard navigation | Reach the applet through panel focus and verify Enter, Space, Menu, and Shift+F10. The isolated controller covers the key handlers. |
| Multiple connected monitors | Verify icon placement and hide/restore behavior with actual connected displays. External layout state synchronization and primary-monitor fallback after reset passed separately. |
| Clean-account ZIP installation | Verify installation, the first panel add, initial icon state, first-run defaults, runtime logs, and removal from the final ZIP in a fresh Cinnamon account. |
| Platform coverage | The test environment is Linux Mint 22.3 with Cinnamon 6.6.9, Nemo 6.6.3, and X11. Wayland, other versions of Mint, Cinnamon, or Nemo, and other desktop environments remain unverified. |

## Clean-account ZIP installation

1. Use a disposable Linux Mint 22.3 Cinnamon VM with a fresh local user named `dp-test` and a virtual disk dedicated to the guest. Sign in to its graphical Cinnamon X11 session. Disable shared host folders, clipboard, drag-and-drop, USB passthrough, and physical disk access. Keep personal accounts and backups out of the guest. Take a baseline snapshot after guest setup, before installing the applet or changing Cinnamon settings. Restore that snapshot for another clean run.
2. Transfer only the candidate ZIP and its matching `.sha256` via a read-only ISO. Using the guest file manager, copy both files into a new `desktop-privacy-test` directory in the guest user’s home. Detach the ISO after copying. Run the remaining steps in a terminal opened inside the guest’s graphical session. Use the guest user’s normal home and session bus.
3. Check the guest identity and starting state. The first command should show `dp-test`, a guest home directory, a Cinnamon desktop and `x11`. Check the Mint, Cinnamon and Nemo versions for the test record. All absence checks must succeed. The final commands must show a writable layout and Nemo autostart set to `true`. Confirm the guest uses a visible layout and displays normal desktop icons before proceeding.

   ```bash
   printf 'User: %s\nHome: %s\nDesktop: %s\nSession: %s\n' \
       "$(id -un)" "$HOME" "$XDG_CURRENT_DESKTOP" "$XDG_SESSION_TYPE"
   cinnamon --version
   dpkg-query -W nemo
   uuid=desktop-privacy@ajxtech
   applet_dir="$HOME/.local/share/cinnamon/applets/$uuid"
   config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/cinnamon/spices/$uuid"
   legacy_dir="$HOME/.cinnamon/configs/$uuid"
   enabled=$(gsettings get org.cinnamon enabled-applets) &&
       [[ $(id -un) == dp-test && $(id -u) != 0 && $XDG_SESSION_TYPE == x11 &&
           $enabled != *":$uuid:"* &&
           ! -e $applet_dir && ! -L $applet_dir &&
           ! -e $config_dir && ! -L $config_dir &&
           ! -e $legacy_dir && ! -L $legacy_dir ]] &&
       printf 'Fresh account checks passed.\n'
   gsettings writable org.nemo.desktop desktop-layout
   gsettings get org.nemo.desktop show-desktop-icons
   gsettings get org.nemo.desktop desktop-layout
   ```

   Stop if the session or baseline differs. Restore the snapshot or use a fresh VM. Before installing, use the guest file manager to create a harmless text file named `privacy-test.txt` in the guest’s Desktop folder. Save the layout and fixture hash for comparison after removal:

   ```bash
   cd "$HOME/desktop-privacy-test" &&
       desktop=$(xdg-user-dir DESKTOP) &&
       sha256sum -- "$desktop/privacy-test.txt" > fixture.sha256 &&
       gsettings get org.nemo.desktop desktop-layout > original-layout
   ```
4. Verify, extract and install as the guest user:

   ```bash
   [[ $(id -un) == dp-test && $(id -u) != 0 && $XDG_SESSION_TYPE == x11 ]] &&
       cd "$HOME/desktop-privacy-test" &&
       sha256sum -c desktop-privacy-1.0.0.zip.sha256 &&
       unzip -t desktop-privacy-1.0.0.zip &&
       mkdir extracted &&
       unzip -q desktop-privacy-1.0.0.zip -d extracted &&
       cd extracted/desktop-privacy-1.0.0 &&
       ./scripts/install.sh
   ```

   Confirm the installer reports the guest user’s applet directory. In **Menu → Preferences → Applets**, find **Desktop Privacy**, add it, and verify that a single instance appears. Confirm icon-only mode, an unassigned shortcut and notifications off. The panel should initially show the visible state. Hide and restore the fixture with the panel icon, then compare its name and hash.
5. Inspect Cinnamon Looking Glass and run `./scripts/verify.sh --logs` from the extracted folder inside the guest. Record new applet-specific errors or warnings from installation, first load and toggling. Record separately if the journal is unavailable. Capture the visible and hidden panel states and the context menu while the guest uses synthetic items.
6. In **Applets**, remove the panel instance. With icons visible again, run `./scripts/uninstall.sh --purge` in the extracted folder. Confirm the panel entry, installed payload and applet preference file are gone. Check that the layout and fixture match the baseline:

   ```bash
   cd "$HOME/desktop-privacy-test" &&
       gsettings get org.nemo.desktop desktop-layout | cmp original-layout - &&
       sha256sum -c fixture.sha256
   ```

   Record pass/fail for checks 01–03, removal and runtime logs, along with the ZIP SHA-256, Mint/Cinnamon/Nemo versions and session type. If a step fails, record the applet-specific evidence before cleanup. Shut down and revert the guest to the baseline snapshot, or discard the disposable VM after retaining the test record.

## Manual acceptance on Cinnamon

Run the remaining checks in the disposable Cinnamon X11 guest described above. Use a separate snapshot before changing themes, panel settings, monitor layout or Nemo autostart. Before any test change, record the initial value and restore it when done.

In a Cinnamon terminal, capture the original settings and keep this terminal open during testing:

```bash
original_layout=$(gsettings get org.nemo.desktop desktop-layout)
original_autostart=$(gsettings get org.nemo.desktop show-desktop-icons)
printf 'Original layout: %s\nOriginal Nemo autostart: %s\n' "$original_layout" "$original_autostart"
trap 'gsettings set org.nemo.desktop desktop-layout "$original_layout"' EXIT
```

The supported setup has Nemo desktop autostart set to `true`. If it is disabled, use a test account where Nemo already owns the desktop. For tests that log out, keep the original layout somewhere accessible after login, then restore it with `gsettings set org.nemo.desktop desktop-layout "'true::false'"` using the captured value in place of the example.

| ID | Procedure and expected result | Status |
| --- | --- | --- |
| 01–03 | Run `./scripts/install.sh` from a fresh ZIP extraction in a clean test account, open **Menu → Preferences → Applets**, and add **Desktop Privacy**. Confirm one panel instance appears. | Catalog entry and working panel instance confirmed. Clean-account installation from the ZIP pending. |
| 04–07 | With icons initially visible, confirm the eye icon. Open a browser or another window, note the wallpaper, and click once. Desktop icons disappear while the wallpaper and open windows remain usable. Click again to restore. Repeat ten deliberate hide/restore cycles and confirm the last requested layout. | Repeated visibility toggling passed. Wallpaper and open applications remained unaffected. Initial-state detection in a clean account remains unverified. |
| 08–09 | Select each of the four layouts in **System Settings → Desktop** where available, or use the layout commands below. Verify the global visibility status for each value. Check the panel icon and hover tooltip against the resulting state. Expected tooltips are **Desktop icons visible — click to hide** and **Desktop icons hidden — click to restore**. | External synchronization and global visibility status passed live for all four layouts. Hover tooltip accuracy passed. |
| 10 | Right-click the applet. Confirm the status row and **Hide desktop icons**/**Show desktop icons** do what the label says. Open **About Desktop Privacy** and **Configure** and confirm native **Remove** is present. Give the panel focus through keyboard navigation where available, then test Enter, Space, Menu and Shift+F10. | Right-click actions and the settings interface passed live. Native About and Remove passed live. Panel keyboard navigation remains unverified. |
| 11–12 | In **Configure**, confirm the shortcut is blank and notifications are off. Assign Ctrl+Alt+H if available, and hold the final key for several seconds with keyboard repeat enabled. Confirm one immediate toggle, no further toggles while held, and no toggle on release. Keep the modifiers held and tap the final key twice in quick succession. Confirm each tap toggles immediately. With notifications enabled, hold the shortcut and confirm the single toggle produces one notification. Try an already assigned shortcut and check the conflict feedback. Change or clear the shortcut and check that the old key no longer toggles. Turn on status text and notifications, check each during a toggle, then turn them off. Remove the applet and confirm the configured key no longer changes layout. | The auto-repeat fix passed live, and the notification flood was resolved during the retest. Shortcut reassignment and disabling passed. Shortcut conflict detection and cleanup after panel removal passed live. |
| 13 | Create a harmless fixture in a test account’s Desktop directory. Compare its name and `sha256sum` before and after toggles. Check only the fixture. | Desktop file integrity passed live. |
| 14–15 | In **System Settings → Themes**, test light and dark Cinnamon panel themes. Use panel settings to test at least two panel heights and adjust symbolic icon size separately. Test a vertical panel if available. Confirm the eye states stay legible, the icon fits the panel, and optional text is omitted on vertical panels. | Light and dark themes, panel resizing, and vertical panel compatibility passed live. Separate symbolic icon sizing passed live. |
| 16 | While icons are hidden, remove and re-add the applet. Hidden state must persist and the new instance must show the eye-off icon. In the test account, repeat after a Cinnamon restart and a logout/login. With a second monitor, check which displays render icons in the all-displays and other-displays layouts, then hide and restore and confirm the saved layout and icon placement return. Repeat with **Reset to defaults** while icons are hidden and confirm the next restore uses the primary display. | Persistence passed after a Cinnamon restart and after logout and login. Restoration after a Cinnamon restart also passed. Hidden state across panel removal and re-addition and the primary-monitor fallback after reset passed live. Actual multi-monitor rendering and restoration remain unverified. |
| 17–18 | While the applet is active, re-run `./scripts/install.sh` and check it stays functional and preferences remain. Remove and re-add it if you need to load replaced code. Remove it through **Applets**, then run `./scripts/uninstall.sh` and reinstall to check preferences. Run `./scripts/uninstall.sh --purge` after panel removal and verify a reinstall starts with defaults. With icons hidden, remove the applet from the panel, run `./scripts/uninstall.sh --restore-icons`, verify icons reappear, and reinstall. | Owner-confirmed passes for in-place update while active, normal uninstall/reinstall with preferences preserved, purge and fresh defaults, uninstall with `--restore-icons`, and reinstall after icon restoration. |
| 19 | In a disposable Cinnamon test account with Nemo desktop autostart disabled, add the applet and check the warning icon and explanatory tooltip. Re-enable Nemo autostart and confirm normal operation resumes. The automated cases cover missing or locked settings. | The warning icon and explanatory tooltip appeared with Nemo autostart disabled. Normal operation resumed after it was re-enabled. |
| 20–21 | Compare `pgrep -u "$USER" -x nemo-desktop` before and after several toggles. Confirm the Nemo desktop process remains and Desktop Privacy adds no persistent process. Run `./scripts/verify.sh --logs` and inspect applet-specific errors after installation, first load and toggling. | Owner-confirmed startup without applet errors. Looking Glass reported a 13 ms load. Nemo retained PID `35341` during the live process-lifetime check. Journal review remains part of clean-account acceptance. |
| 22 | In a test account, choose a shortcut, enable status text and notifications, and hide icons. Choose **Configure → More options → Reset to defaults**. Check that the controls revert, the shortcut is released, the text disappears, and icons stay hidden until you restore them. If using an all-displays layout before hiding, verify that the first restore after reset uses the primary display. | Native reset and primary-monitor fallback passed live. Isolated tests cover the reset backend and applet response. Actual multi-monitor restoration remains unverified under check 16. |

External changes for checks 08–09:

```bash
gsettings set org.nemo.desktop desktop-layout "'false::false'"
gsettings set org.nemo.desktop desktop-layout "'true::false'"
gsettings set org.nemo.desktop desktop-layout "'true::true'"
gsettings set org.nemo.desktop desktop-layout "'false::true'"
```

After the tests, restore and verify the original value, then remove the exit trap:

```bash
gsettings set org.nemo.desktop desktop-layout "$original_layout"
test "$(gsettings get org.nemo.desktop desktop-layout)" = "$original_layout" && trap - EXIT
```

Record the Mint, Cinnamon and Nemo versions, display type, check IDs and pass/fail results. Share applet-specific error lines only.
