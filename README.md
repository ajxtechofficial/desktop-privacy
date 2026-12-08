# Desktop Privacy for Linux Mint Cinnamon

Desktop Privacy is a Linux Mint Cinnamon applet that hides desktop icons with one click and restores them when you’re done. Use it before recording a tutorial, sharing your screen, or giving a demonstration.

Version 1.0.0 by Asad Bilal · Applet ID `desktop-privacy@ajxtech`

[GitHub repository](https://github.com/ajxtechofficial/desktop-privacy) · [v1.0.0 release](https://github.com/ajxtechofficial/desktop-privacy/releases/tag/v1.0.0)

## What Desktop Privacy does

- Left-click to hide or restore Nemo desktop icons. The eye icon and tooltip follow Cinnamon’s Desktop settings.
- Right-click for the current state, hide/show, About, Configure and Cinnamon’s normal Remove action.
- Turn on status text, a keyboard shortcut, or notifications in Configure. All three are optional and off by default.
- Restore the previous Nemo monitor layout when it was saved. The current visibility is preserved across applet removal, Cinnamon restart and login.

## Install Desktop Privacy

[Download the installation ZIP](https://github.com/ajxtechofficial/desktop-privacy/releases/download/v1.0.0/desktop-privacy-1.0.0.zip) and [its SHA-256 checksum](https://github.com/ajxtechofficial/desktop-privacy/releases/download/v1.0.0/desktop-privacy-1.0.0.zip.sha256). Before extracting, keep both files in the same directory and run `sha256sum -c desktop-privacy-1.0.0.zip.sha256` there.

From the source directory or the extracted `desktop-privacy-1.0.0` release ZIP, run the installer as your regular user.

```bash
./scripts/install.sh
```

The installer copies the applet to `~/.local/share/cinnamon/applets/desktop-privacy@ajxtech/`. Open **Menu → Preferences → Applets**, select **Desktop Privacy** on the installed list, and click **Add (+)**.

For an update, rerun `./scripts/install.sh`. Cinnamon keeps applet preferences in your user configuration directory. If the panel is still running the previous code, remove and re-add the applet and keep its preferences if Cinnamon asks. Reopen the Applets settings if its list was already open during installation.

## Hide desktop icons before screen recording

1. Click the eye icon before recording. The eye-off icon means Nemo is configured to hide icons on every desktop display.
2. Check your recording preview for other visible material before going live.
3. Click again to restore. You can also use **Hide desktop icons** or **Show desktop icons** in the right-click menu.

The applet implements Enter and Space for activation and Menu or Shift+F10 for the context menu. Panel focus and navigation with those keys await live verification. Optional status text appears on horizontal panels.

### Optional keyboard shortcut

Right-click the applet and select **Configure**. In **Toggle desktop icons**, click an empty shortcut field and press your chosen combination. Try **Ctrl+Alt+H** if it is free. Cinnamon may flag an existing assignment. Choose another combination if the applet reports a registration failure. Clear the shortcut fields to disable it.

### Reset preferences

Right-click the applet and choose **Configure → More options → Reset to defaults**. Cinnamon clears the shortcut and saved monitor layout and turns off status text and notifications. Nemo keeps using its current layout until you toggle or change it. If the icons are hidden when you reset, the next restore shows them on the primary display.

## Compatibility and testing

| | Desktop Privacy 1.0.0 |
| --- | --- |
| Tested | Linux Mint 22.3, Cinnamon 6.6.9, Nemo 6.6.3, and X11 |
| Required | Cinnamon 6.6 or newer and Nemo managing the desktop with a compatible, writable `org.nemo.desktop` `desktop-layout` setting |
| Unverified | Wayland, other Mint, Cinnamon, or Nemo versions, actual multi-monitor rendering and restoration, live panel keyboard navigation, and clean-account installation from the ZIP |

The installer uses Bash, Python 3, `gsettings`, `flock`, and standard file utilities included with the tested Mint version. Installation and use work offline under your normal user account. [Full test results](docs/TESTING.md#unverified-compatibility)

## Frequently asked questions

### Where can I download Desktop Privacy?

Version 1.0.0 is available from the GitHub release. Download the ZIP and checksum, then follow the [installation instructions](#install-desktop-privacy). The [Cinnamon Spices submission](https://github.com/linuxmint/cinnamon-spices-applets/pull/9432) is awaiting maintainer approval.

### Can I hide desktop icons without deleting my files?

Yes. Desktop Privacy changes whether Nemo displays icons on the desktop. Your files and folders stay in place and remain accessible in the file manager.

### Can I toggle desktop icons with a keyboard shortcut?

Yes. The optional shortcut starts unassigned. Open **Configure** and set **Toggle desktop icons** to an available key combination. [Shortcut setup](#optional-keyboard-shortcut)

### Does it hide everything on my screen?

It hides desktop icons. Windows, notifications, and anything else visible in your recording area still need your attention. Preview the capture before recording or sharing. [Privacy and limitations](#privacy-and-limitations)

### Does it support Wayland or more than one monitor?

Live testing used X11 on Linux Mint 22.3. The applet follows Nemo’s configured display layout, and the primary-display fallback after a preferences reset passed. Wayland and rendering and restoration with multiple connected monitors remain unverified. [Compatibility and testing](#compatibility-and-testing)

### Why does the panel icon show a warning?

Hover over it to see the reason. Nemo desktop autostart may be disabled, or the desktop layout setting may be unavailable. If icons stay hidden after removal, use Cinnamon’s Desktop settings or the [restoration command](#emergency-restoration).

## Uninstall

Remove **Desktop Privacy** from the panel through its right-click **Remove** action or via **Applets**. To keep your preferences for a future reinstall, run:

```bash
./scripts/uninstall.sh
```

For a complete uninstall, run `./scripts/uninstall.sh --purge`. This also removes Desktop Privacy’s own settings JSON from Cinnamon’s current and legacy configuration directories. `--purge-config` is an alias for `--purge`.

Nemo keeps using its current layout after either uninstall. Add `--restore-icons` to explicitly restore visibility. When combined with `--purge`, restoration uses the saved layout before the preference files are removed. If no saved layout is available, restoration uses the primary display.

### Emergency restoration

This works after uninstalling. Run it as your normal user in your Cinnamon session:

```bash
gsettings set org.nemo.desktop desktop-layout "'true::false'"
gsettings get org.nemo.desktop desktop-layout
```

Use `'true::true'` inside the same quotes for all displays. You can also select a visible layout under **System Settings → Desktop**.

## Troubleshooting

- **The setting is unavailable.** Check `gsettings range org.nemo.desktop desktop-layout` and `gsettings get org.nemo.desktop show-desktop-icons`. Nemo must manage the session’s desktop. `show-desktop-icons` is the older autostart gate. Cinnamon’s live visibility selector is `desktop-layout`.
- **Permission or policy error.** `gsettings writable org.nemo.desktop desktop-layout` should return `true`. If it returns `false`, the session policy controls this setting.
- **The indicator changes but the icons do not.** Open Cinnamon’s Desktop settings and try a known visible layout. Check whether the session runs Nemo as its desktop manager. Use `./scripts/verify.sh --logs` from the source or package directory for applet-specific Cinnamon journal entries.
- **Icons remain hidden after removal.** Run the emergency restoration command above.

## Privacy and limitations

Hiding desktop icons provides visual privacy. It offers no file encryption, access control, or protection against recording notifications, windows, file picker contents or other on-screen information. Files remain accessible normally. The applet changes Nemo’s layout preference and stores the previous visible monitor layout in Cinnamon’s applet preferences. It does not inspect desktop files, send telemetry, alter the wallpaper, or close any applications.

The indicator reports Nemo’s configured layout. Actual rendering depends on a running Nemo desktop and the available monitors. For example, a secondary-only layout has no visible icons while only the primary display is connected. Confirm the result in your recording preview. A layout hidden outside the applet may have no saved monitor preference, in which case restoration defaults to the primary display.

## Development

The applet lives in `applet/desktop-privacy@ajxtech/`. Run `./scripts/verify.sh` on Mint Cinnamon for the isolated checks. See the [architecture](docs/ARCHITECTURE.md), [test results and manual checklist](docs/TESTING.md), and [release procedure](docs/RELEASING.md).

## License

Desktop Privacy 1.0.0 is licensed under the MIT License, copyright © 2026 Asad Bilal. [LICENSE](LICENSE) · [Release licensing audit](docs/RELEASING.md#license-audit)
