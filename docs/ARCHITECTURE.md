# Architecture

Desktop Privacy runs inside Cinnamon as a single panel applet. The applet’s runtime consists of `applet.js`, `visibility.js`, native Cinnamon metadata and settings JSON, and icons in the applet directory. Bash scripts provide installation and removal separately from the applet runtime.

## Live visibility

`DesktopVisibility` validates the `org.nemo.desktop` schema, the string `desktop-layout` key and the boolean `show-desktop-icons` key via `Gio.SettingsSchemaSource`. Cinnamon’s Desktop settings bind to `desktop-layout`, and Nemo chooses a real or blank desktop window for each display according to that value. The boolean is a deprecated Nemo autostart gate. The applet reads it to recognize disabled desktop management and writes only the layout key. [Nemo Desktop preferences](https://github.com/linuxmint/nemo/blob/6.6.3/libnemo-extension/nemo-desktop-preferences.c#L49-L60), [Nemo desktop window setup](https://github.com/linuxmint/nemo/blob/6.6.3/src/nemo-desktop-manager.c#L283-L378).

| Nemo layout | Icon behavior in the configured layout |
| --- | --- |
| `true::false` | Primary display only |
| `true::true` | All displays |
| `false::true` | Other displays only |
| `false::false` | Hidden on all displays |

Every action reads the current GSettings value and writability. Before hiding, the applet saves the current visible layout as a generic Cinnamon preference. If saving the layout fails, the icons stay visible. After a write, the applet checks acceptance and reads the effective GSettings value. Gio handles disk persistence asynchronously. An already hidden state restores the saved visible layout or the primary-only default. Nemo’s persisted value is the only visibility state. The stored restoration layout is a previous monitor preference. The applet observes external layout, autostart and writability changes and updates its UI from fresh settings reads. External and applet writes use GSettings’ normal last-write behavior.

## Cinnamon integration

`DesktopPrivacyApplet` extends `TextIconApplet`. It uses the native symbolic file icon path, `TextIconApplet` panel sizing, the focusable St actor, and `PopupMenuItem` for status and the toggle. The native context menu supplies About, Configure and Remove. A matching PNG is supplied for the Applets catalog.

`Settings.AppletSettings` binds the status text, notification switch, optional shortcut and remembered monitor layout. Cinnamon owns the preference JSON under `${XDG_CONFIG_HOME:-$HOME/.config}/cinnamon/spices/desktop-privacy@ajxtech/`. Its native reset restores the schema defaults, and the running applet uses the cleared monitor layout on its next restore action. The applet uses `Main.keybindingManager` for registration and replacement and ignores repeated key events from Muffin. `Main.notify` is used only for opted-in, confirmed applet actions. Notifications are separate from Nemo signals, so changing the layout elsewhere only refreshes the panel.

On removal, the applet releases any registered hotkey, finalizes its Cinnamon settings, disconnects the key handler and removes the Gio signals. Cleanup performs no layout write. The applet uses no timers, monitoring process, file operations against the desktop directory, or extra runtime executable.

## Translation

Cinnamon binds the applet UUID to the user locale directory when it loads the applet. The controller uses Cinnamon’s applet translator, and the Nemo adapter looks up its diagnostics in the same domain. The template under `applet/desktop-privacy@ajxtech/po/` includes panel text, notifications, metadata and visible settings. English is the fallback.

Regenerate the template with `cinnamon-xlet-makepot applet/desktop-privacy@ajxtech` from the repository root. The Cinnamon extraction tool uses GNU gettext and Python polib. Translators can place a language’s PO file alongside the template and use `cinnamon-xlet-makepot --install applet/desktop-privacy@ajxtech` to test the compiled catalog locally.

## Installation architecture

`scripts/common.sh` defines the payload and recovery helpers. The installer stages only the required files, validates the applet identity, and rolls back failed updates without changing applet preference files. The uninstaller confirms ownership, removes only manifest files and preserves configuration by default. `--purge` and `--purge-config` remove only `desktop-privacy@ajxtech.json` from the applet’s current and legacy Cinnamon configuration directories, then remove the applet-specific directories if empty. The purge checks the file and its applet configuration path for symlinks before deletion. `--restore-icons` explicitly changes the Nemo desktop layout and runs before purge when combined. Both scripts serialize payload file operations on the local applets directory.
