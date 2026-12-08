# Changelog

## 1.0.0

- Adopted the MIT License for Desktop Privacy’s original code, documentation, and applet icons. The release ZIP includes the license and omits desktop captures containing third-party artwork.
- Fixed repeated visibility toggles while holding the configured shortcut by reading Clutter’s key-event repeat flag. Separate presses still toggle immediately. Automated regression checks and the owner’s live retest passed. The live retest confirmed that holding the shortcut no longer floods notifications and that reassignment and disabling work.
- Fixed panel startup on Cinnamon 6.6.9 by using the supported constructor option for the informational menu row.
- Native Cinnamon panel button and context menu for hiding and restoring Nemo desktop icons.
- Eye, eye-off and unavailable panel states with matching tooltips and keyboard navigation.
- Optional status text, keyboard shortcut and transient notifications, disabled by default.
- Live synchronization with Nemo layout changes and restoration of the previous monitor layout.
- User-local install, update, uninstall and recovery commands with isolated verification.
- Added `--purge` for complete uninstallation. The existing `--purge-config` spelling remains available.
- Cinnamon’s native **Reset to defaults** now clears the remembered monitor layout immediately in the running applet.
- Owner-confirmed live testing on Linux Mint 22.3 and Cinnamon 6.6.9 covered the panel icon, desktop icon hiding and restoration, status text, icon-only mode, and the settings interface.
- Owner-confirmed both uninstall paths. Normal reinstall preserved preferences, and fresh installation after `--purge` loaded defaults. The applet worked after reinstallation.
- Owner-confirmed the native **Reset to defaults** action, uninstallation with `--restore-icons`, reinstallation after icon restoration, and in-place update while the applet remained active.
- Earlier live testing confirmed single-tap shortcut activation, optional notifications, right-click menu actions, light and dark themes, panel resizing, and visibility persistence and restoration after a Cinnamon restart. Looking Glass recorded a 13 ms load, and the owner reported startup without applet errors.
- Owner-confirmed live acceptance covered repeated visibility toggling, accurate hover tooltips, desktop file integrity, wallpaper and open applications remaining unaffected, visibility persistence across logout and login, and vertical panel compatibility.
- Live external synchronization passed for all four Nemo layouts. The global status matched the configured layout. Actual multi-monitor rendering and restoration remain unverified.
- Owner-confirmed live acceptance covered the native About and Remove entries, hidden state after panel removal and re-addition, shortcut cleanup after removal, shortcut conflict detection, separate symbolic icon sizing, and primary-monitor fallback after resetting preferences.
- Nemo retained PID `35341` during the live process-lifetime check. Disabling Nemo autostart displayed a warning icon and explanatory tooltip, and re-enabling it restored normal operation.
- Remaining live checks and publication requirements are tracked in the release documentation.
