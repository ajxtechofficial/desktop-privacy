# Releasing Desktop Privacy 1.0.0

The 1.0.0 release candidate is MIT-licensed. On Linux Mint 22.3 with Cinnamon 6.6.9, Asad Bilal confirmed the core applet controls, normal uninstall and reinstall with preferences preserved, fresh defaults after `--purge`, the native reset action, uninstall with `--restore-icons`, reinstall after icon restoration, and in-place update while the applet remained active.

The owner also confirmed single-tap shortcut activation, optional notifications, right-click menu actions, light and dark themes, panel resizing, visibility persistence and restoration after a Cinnamon restart, and startup without applet errors. The global applet status followed all four configured Nemo layouts. The follow-up live run confirmed repeated toggling, accurate tooltips, desktop file integrity, wallpaper and open applications remaining unaffected, logout and login persistence, and vertical panel compatibility. The shortcut retest confirmed the auto-repeat fix, resolution of notification flooding, reassignment, and disabling. [Live acceptance results](TESTING.md#live-acceptance-results)

The latest live run confirmed native About and Remove, hidden state after panel removal and re-addition, shortcut cleanup after removal, shortcut conflict detection, separate symbolic icon sizing, and the primary-monitor fallback after resetting preferences. Nemo retained PID `35341`. Disabling Nemo autostart showed a warning icon and explanatory tooltip, and re-enabling it restored normal operation. [Live acceptance results](TESTING.md#live-acceptance-results)

## Remaining verification and distribution work

- **Clean-account acceptance.** Install the final verified ZIP, check initial state and first-run defaults, review the Cinnamon journal, and verify removal in a fresh Cinnamon account. [Clean-account procedure](TESTING.md#clean-account-zip-installation)
- **Outstanding desktop checks.** Panel keyboard navigation and actual multi-monitor compatibility remain unverified. Check icon placement and layout restoration with multiple connected displays. [Manual acceptance checklist](TESTING.md#manual-acceptance-on-cinnamon)
- **Platform coverage.** Wayland, other Mint, Cinnamon, and Nemo versions, and other desktop environments remain unverified. [Compatibility record](TESTING.md#unverified-compatibility)
- **Cinnamon Spices.** Submission completed. Maintainer approval is pending. [Pull request #9432](https://github.com/linuxmint/cinnamon-spices-applets/pull/9432)

## License audit

Asad Bilal approved the MIT License for 1.0.0. The audit covered the JavaScript, shell scripts and inline Python, JSON, tests, documentation, and each applet icon against the file history and distribution inventory. The three symbolic SVGs and 96 × 96 catalog PNG are original project artwork. The release contains no vendored third-party source, fonts, binaries, or dependency archives. Include the MIT notice with copies of the applet payload. [Project license](../LICENSE) · [MIT License reference](https://opensource.org/license/mit)

The applet uses installed Cinnamon and CJS APIs, Muffin/Clutter, GLib/Gio and ATK, and Nemo’s installed GSettings schema. Installation, packaging, and verification use system Bash, Python, Git, GSettings, systemd journal tooling, and standard Unix utilities. The audit checked the platform packages’ installed copyright notices. The release ships the project’s API calls and scripts. The platform components and command-line tools remain separate system dependencies under their upstream terms.

## Publication checkout

The GitHub checkout begins with a reviewed 1.0.0 snapshot. Its history and release ZIP contain only the original applet artwork. The complete development history and desktop captures are retained in private project storage.

## Build the release files

1. Run the verification and packaging commands from the project root:

   ```bash
   ./scripts/verify.sh
   ./scripts/package.sh
   (cd dist && sha256sum -c desktop-privacy-1.0.0.zip.sha256)
   unzip -t dist/desktop-privacy-1.0.0.zip
   ```

2. Complete the outstanding [manual acceptance checks](TESTING.md#manual-acceptance-on-cinnamon) and use the [clean-account procedure](TESTING.md#clean-account-zip-installation) with the rebuilt ZIP and checksum. Record installation, first-run behavior, runtime logs and removal against that checksum.

The ZIP includes the applet, original applet icons, MIT notice, Bash commands, documentation, and test files. The archive opens into `desktop-privacy-1.0.0/`. For standalone distribution, copy `LICENSE` alongside the files from `applet/desktop-privacy@ajxtech/`.

## GitHub release

On 2026-12-08, Asad Bilal confirmed that the public repository, reviewed source, annotated `v1.0.0` tag, and release were published. He confirmed both asset uploads and local checksum verification. [GitHub repository](https://github.com/ajxtechofficial/desktop-privacy) · [v1.0.0 release](https://github.com/ajxtechofficial/desktop-privacy/releases/tag/v1.0.0)

The published tag identifies the 1.0.0 source snapshot. Subsequent documentation changes belong on the main branch. [Installation ZIP](https://github.com/ajxtechofficial/desktop-privacy/releases/download/v1.0.0/desktop-privacy-1.0.0.zip) · [SHA-256 checksum](https://github.com/ajxtechofficial/desktop-privacy/releases/download/v1.0.0/desktop-privacy-1.0.0.zip.sha256)

## Cinnamon Spices submission

Reviewed the Cinnamon Spices applets repository on 2026-12-08. The staged `desktop-privacy@ajxtech/info.json` uses the confirmed GitHub handle `ajxtechofficial`. Spices requires `UUID/screenshot.png` showing the applet in use. The optional README sits alongside it. The `files/` directory must contain only `UUID/`, which contains the applet source, `metadata.json` and a square `icon.png`. [Spices submission guide](https://github.com/linuxmint/cinnamon-spices-applets#file-structure), [official validator](https://github.com/linuxmint/cinnamon-spices-applets/blob/master/validate-spice).

The listing screenshot is a lossless crop of the running panel applet showing the crossed-out eye and **Hidden** status. It is staged under `desktop-privacy@ajxtech/screenshot.png`.

For a future authorized submission, stage the following under the Spices applets checkout:

```text
desktop-privacy@ajxtech/
├── info.json
├── screenshot.png
├── README.md
└── files/
    └── desktop-privacy@ajxtech/
        ├── LICENSE
        ├── applet.js
        ├── visibility.js
        ├── metadata.json
        ├── settings-schema.json
        ├── icon.png
        └── icons/
```

Copy the applet payload and MIT notice from this project. Use a Spices-specific README that explains how to use the applet and keep the runtime fully self-contained. The validator also checks metadata UUID matching, ASCII metadata, reserved keys and translation file placement. Run `./validate-spice desktop-privacy@ajxtech` from the Spices checkout, review the code against the current repository guidance, and open a pull request only with authorization. [Spices review guidance](https://github.com/linuxmint/cinnamon-spices-applets/blob/master/.github/copilot-instructions.md).

The separate local staging checkout contains the listing, tagged runtime, license, reviewed screenshot, and pull request draft. The official validator passed on the completed directory.

On 2026-12-09, Asad Bilal confirmed that the UUID was available upstream and the official upstream validator passed without errors. He confirmed creation of the fork, push of branch `add-desktop-privacy` with submission commit `11906ec03`, and successful opening of the pull request. Submission is complete and maintainer approval is pending. [Pull request #9432](https://github.com/linuxmint/cinnamon-spices-applets/pull/9432)
