# Desktop Privacy project status

Product owner and developer: Asad Bilal. Applet UUID: `desktop-privacy@ajxtech`. Target version: `1.0.0`. Local timestamps use Asia/Karachi (UTC+05:00).

## Current status · 2026-12-09

The owner confirmed repeated visibility toggling, accurate hover tooltips, desktop file integrity, wallpaper and open applications remaining unaffected, visibility persistence across logout and login, and vertical panel compatibility. The shortcut retest confirmed the auto-repeat fix, resolution of notification flooding, reassignment, and disabling. Earlier live passes covered optional notifications, right-click actions, light and dark themes, panel resizing, and visibility persistence and restoration after a Cinnamon restart. External changes to all four Nemo layouts updated the applet’s global status.

Startup passed without applet errors. Cinnamon Looking Glass recorded `Loaded applet desktop-privacy@ajxtech in 13 ms`.

Earlier live passes covered the core panel controls, native reset, normal uninstall/reinstall with preferences preserved, fresh defaults after `--purge`, uninstall with `--restore-icons` followed by reinstall, and in-place update while active. The [acceptance results](TESTING.md#live-acceptance-results) record the evidence.

The latest live run confirmed the native About and Remove entries, hidden state after panel removal and re-addition, shortcut cleanup after removal, shortcut conflict detection, separate symbolic icon sizing, and primary-monitor fallback after resetting preferences. Nemo’s process retained PID `35341`. Disabling Nemo autostart showed a warning icon and an explanatory tooltip, and re-enabling it restored normal operation.

The earlier acceptance-only 1.0.0 ZIP passed source verification, checksum and archive integrity checks, and isolated tests from a fresh extraction. That ZIP’s SHA-256 was `e3869cc29446657328802275f1278b6b026ea7d126f66f45198bb824a9892fca`.

The development checkout retained six original captures of the hidden and visible states, the context menu, and settings. Two visible-state captures showed personal desktop filenames and document thumbnails. The captures remain in private project storage. The publication checkout starts from a reviewed snapshot with a separate Git history.

Asad Bilal approved the MIT License for 1.0.0. The earlier 22-file MIT verification ZIP had SHA-256 `7c83f4f6be3c7c990be8dfbc3d493b7f53499da78105e785c0be39de398e0ac5`. The publication candidate contains the same applet and MIT notice with public-facing documentation. Its SHA-256 is `58c8ca09606da73671cb049059ed1e94de16fdca213ae48d91a2ec06342f4c7d`. [License audit and release procedure](RELEASING.md#license-audit)

### Remaining validation and distribution work

- **Clean-account ZIP acceptance (01–03 and part of 04–07 and 20–21).** Verify installation, first panel add, initial state, first-run defaults, runtime logs, and removal using the final ZIP in a fresh Cinnamon account. [Clean-account procedure](TESTING.md#clean-account-zip-installation)
- **Panel keyboard navigation and actual multi-monitor compatibility (parts of 10 and 16).** Verify keyboard focus and activation on the panel, and icon placement and layout restoration with multiple connected displays. [Manual acceptance checklist](TESTING.md#manual-acceptance-on-cinnamon)
- **Platform coverage.** Wayland, other versions of Mint, Cinnamon, or Nemo, and other desktop environments remain unverified. [Compatibility record](TESTING.md#unverified-compatibility)
- **Cinnamon Spices.** Submission completed. Maintainer approval is pending. [Pull request #9432](https://github.com/linuxmint/cinnamon-spices-applets/pull/9432)

## 2026-12-08 00:56 +05:00 · Phase 0 · Read-only environment audit

- **Task and reason.** Audited the installed desktop, native API sources and the working directory before writing implementation code. The intended acceptance criteria are a reliable one-action hide/restore, synchronization with external settings, untouched desktop files, user-local lifecycle, verified packaging, and confirmed manual Mint Cinnamon tests.
- **Environment.** `/etc/os-release` identified Linux Mint 22.3 (Zena). Session variables reported `X-Cinnamon`, `cinnamon`, and `x11`. `cinnamon --version`, `cjs --version`, and `dpkg-query` identified Cinnamon 6.6.9, CJS 115.1, Nemo 6.6.3, and dconf 0.40.0. `nemo --version` and `xdpyinfo` could not open the display. `loginctl show-session` could not reach the bus, and no host Cinnamon or Nemo process was visible in the sandbox process namespace. The user-session check did not verify that Nemo was running.
- **GSettings.** `gsettings list-schemas`, `list-keys`, `range`, `get`, and `writable` found `org.nemo.desktop`, the `show-desktop-icons` boolean (`true`, writable by reported policy), and the `desktop-layout` string (`'true::false'`, writable by reported policy). The first reads emitted dconf warnings because `/run/user/1000` is read-only in this sandbox. Repeating the read-only probes with a temporary `XDG_RUNTIME_DIR` gave the same values without warnings. Reported writability does not prove that a live write can commit from this sandbox. No setting was written.
- **Nemo decision.** The installed schema marks `show-desktop-icons` deprecated, and the installed Nemo autostart desktop entry uses it to decide whether to launch Nemo. Cinnamon’s installed `cs_desktop.py` and the matching Nemo source bind Desktop settings and live rendering to `desktop-layout`. Nemo accepts primary, all, other displays, and none (`false::false`). Use this layout as the writable visibility setting and monitor the boolean as an autostart prerequisite. Changing the layout avoids deliberately stopping or spawning Nemo. [Nemo Desktop preferences](https://github.com/linuxmint/nemo/blob/6.6.3/libnemo-extension/nemo-desktop-preferences.c#L49-L60), [Nemo desktop manager](https://github.com/linuxmint/nemo/blob/6.6.3/src/nemo-desktop-manager.c#L283-L378).
- **Cinnamon APIs.** Reviewed `/usr/share/cinnamon/js/ui/{applet,appletManager,popupMenu,settings,keybindings,main}.js`, installed `settings-example`, `menu`, and other stock applets, as well as local icon assets. `TextIconApplet` supports symbolic file icons, panel icon scaling and optional text. `PopupMenuItem` works with Cinnamon’s default context menu, and Cinnamon adds About, Configure and Remove. `AppletSettings.bind()` and `finalize()` manage native preferences. `Main.keybindingManager.addHotKey()` reports success and `removeHotKey()` releases it. Ctrl+Alt+H did not match active WM or media settings queried and the custom list was empty; registering the key in a live session remains pending. `Main.notify` supports transient opt-in feedback. Eye icons were not present in every inspected theme, so bundle original symbolic icons.
- **Repository and logs.** `rg --files --hidden`, `git status`, `git log`, and `git rev-parse` found no existing project files or initialized repository. The `.git` directory is an empty, read-only mount. A Cinnamon-filtered `journalctl --user -b` query returned no records visible here. No personal desktop files or unrelated journal entries were inspected.
- **Next and status.** Initialize the project and continue through core settings, native UI, preferences, lifecycle scripts, isolated tests, documentation and release preparation. Live testing requires an interactive user session and approval before agent-driven desktop changes.

## 2026-12-08 00:59 +05:00 · Phase 1 · Project initialization

- **Task and files.** Created the project directories, scope and architecture overview, acceptance-test stub, changelog and Git ignore rules. These establish the verified implementation approach and the release criteria before coding.
- **Git.** The in-place `git init --initial-branch=main` failed with a read-only filesystem error at `.git/info/`. Initialized independent Git metadata under `/tmp` for worktree commits and will export a portable bundle in `dist/`. The workspace’s protected `.git` remains empty. No remotes are involved.
- **Decisions and next steps.** License selection is pending owner approval. Implement and test the Nemo settings adapter next. All live checks remain pending.

## 2026-12-08 00:59 +05:00 · Phase 2 · Gio visibility adapter

- **Prior commit.** Phase 0/1 audit and initialization were committed as `172b62d2930517a5226ed9bd3cbab7ad63cefe71`.
- **Task, reason and files.** Added `visibility.js` and an isolated CJS test. The adapter validates schema and key types, reads the native state, observes layout, autostart, and writability changes, and writes only the layout key. It checks setter acceptance and reads the effective value after synchronizing Gio. It records the previous layout through the caller before hiding, and restores primary-display visibility when no previous visible layout is available.
- **Verification.** `GSETTINGS_BACKEND=memory cjs -I applet/desktop-privacy@ajxtech tests/visibility.js` passed on CJS 115.1 with the installed Nemo schema. It covered all three visible layouts, external updates, missing schema, invalid layout, disabled autostart, restoration and signal cleanup.
- **Status and next step.** Core behavior is verified at the Gio settings level. Graphical application and lock/write failures still need coverage. Implement the native panel UI next.

## 2026-12-08 01:02 +05:00 · Phase 3 · Native panel controls

- **Prior commit.** Phase 2 was committed as `2e40920767cd2cbed9555c73455f0b66c44e3237`.
- **Task, reason and files.** Added `applet.js`, `metadata.json`, original symbolic eye, eye-off and warning icons, and the Applets catalog PNG. The applet uses `TextIconApplet`, native panel scaling and the built-in context menu. Added status, a state-specific action, an accessible button role/name, keyboard activation and menu access. The Catalog exposes the 1.0.0 metadata and one panel instance because layout is user-wide.
- **Verification.** `node --check`, Python JSON parsing, GdkPixbuf SVG loading for PNG creation, and a CJS controller test passed. The controller drove initial and external updates, click, menu, keyboard, errors and removal against Gio’s memory backend. Enabled UI, themes and real focus behavior still need manual verification.
- **Status and next step.** Panel controller is implemented. Add native applet preferences and the opt-in shortcut.

## 2026-12-08 01:04 +05:00 · Phase 4 · Preferences and shortcut

- **Prior commit.** Phase 3 was committed as `98b9994297df9f9357b06d4708a01c01dc408f9a`.
- **Task, reason and files.** Added `settings-schema.json`, native preference bindings, optional status text, transient notifications after confirmed applet changes, and an optional shortcut. The native preference file records the previous monitor layout and allows recovery across sessions. Visibility itself stays in Nemo’s setting. The applet unregisters accelerators and finalizes preferences on removal.
- **Verification.** The CJS controller tests passed with defaults, preference updates, notification behavior, shortcut registration, rebinding, simulated conflict, held-key suppression and cleanup. A fresh applet controller restored the persisted monitor layout. Node syntax and Python JSON checks passed. The installed Muffin Clutter typelib exposes the repeated-event flag. Cinnamon’s native keyboard chooser and actual grabs still require graphical confirmation.
- **Status and next step.** Preferences are implemented. Add and verify user-local installation and safe removal.

## 2026-12-08 01:10 +05:00 · Phase 5 · User-local installation and removal

- **Prior commit.** Phase 4 was committed as `cc82321df5cd31b6ea63f92af6e25a874d887ed4`.
- **Task, reason and files.** Added executable `scripts/install.sh`, `scripts/uninstall.sh`, a shared manifest and preflight helper, and `tests/lifecycle.sh`. Installation checks the Cinnamon session, version and Nemo layout setting. It stages the payload with rollback for updates and preserves local preferences and unrelated files. Removal checks for an active panel entry where available. It removes only known applet files, with separate opt-in restoration and configuration cleanup flags.
- **Verification.** Bash syntax and help checks passed. The isolated lifecycle test passed with a synthetic home path containing spaces and GSettings’ keyfile backend. It covered clean install, forced update rollback, reinstallation, active-app removal refusal, preferences preservation and purge, optional monitor-layout restoration, unexpected metadata and symlink refusal. A synthetic Desktop snapshot matched before and after.
- **Status and next step.** The scripts are verified in isolation. The live panel and catalog remain pending. Build the unified verification command and complete the acceptance testing instructions.

## 2026-12-08 01:12 +05:00 · Phase 6 · Automated verification and manual test handoff

- **Prior commit.** Phase 5 was committed as `134d772924657840efa21774415f2864d6e9d884`.
- **Task, reason and files.** Added `scripts/verify.sh`, expanded locked and failed-write tests, and replaced the test stub with actual results and a 21-point graphical test protocol. Manual testing includes capture and restoration of the original setting and an applet-only log query.
- **Verification.** The executable verification script passed metadata, schema, icons, CJS, Bash, mock UI, isolated lifecycle and Git whitespace checks. The applet-filtered journal query exposed no matching entries. A count-only X session log scan found no matching lines. A private D-Bus probe also failed because this sandbox disallows binding its socket.
- **Status and next step.** Automated checks passed. Live Cinnamon, Nemo rendering, visual acceptance, and final runtime log checks remain pending user confirmation. Complete usage, architecture, and release documentation, then verify the private package.

## 2026-12-08 01:15 +05:00 · Phase 7 · User, developer and release documentation

- **Prior commit.** The automated and documentation portion of phase 6 was committed as `0b3408fb2694b774b94c4c9c4918f8ec3f651870`.
- **Task, reason and files.** Expanded the README and architecture, maintained the changelog, and documented packaging, GitHub release and current Cinnamon Spices requirements. Documented settings persistence, recovery, tested compatibility, install and uninstall behavior, visual privacy scope and screenshots pending. Added a license decision notice without selecting a license.
- **Verification.** Reviewed documented settings and paths against the scripts, checked both applet modules with `node --check`, and loaded the visibility module through Cinnamon’s actual local `fileUtils.requireModule` in CJS with an isolated memory backend. Reviewed the official Spices repository requirements and validator source.
- **Status and next step.** Operational documentation is ready for private verification. License approval and genuine screenshots are pending. Build and verify the ZIP and portable Git history.

## 2026-12-08 01:18 +05:00 · Phase 8 · Private 1.0.0 release package

- **Prior commit.** Phase 7 was committed as `1d4e3f6e1ece074c6f5115961ddbee2d5305939f`.
- **Task, reason and files.** Added `scripts/package.sh`, verified the 1.0.0 metadata, and set Cinnamon’s native About contributor field. The package script writes the allowlisted archive and SHA-256 checksum in `dist/` and validates each member and its permissions before replacing the output files.
- **Verification.** The expanded verification suite passed on the source tree, including Cinnamon’s native module loader for the Gio adapter. The archive contained all 22 expected files with executable installer and uninstaller entries. `sha256sum -c`, `unzip -t`, and the suite from the extracted ZIP passed against isolated data. The Phase 8 review also checked JavaScript syntax, the catalog icon, version data, applet process boundaries and Spices metadata requirements.
- **Artifacts.** `dist/desktop-privacy-1.0.0.zip` and `dist/desktop-privacy-1.0.0.zip.sha256` are available for private verification. The applet implementation, isolated testing, recovery documentation and packaging are ready.
- **Remaining work.** Restore the exported Git history into a normal checkout if desired. Confirm the hands-on tests and screenshots from `docs/TESTING.md`, obtain the owner’s distribution license decision, and confirm the Spices author account before a future submission. The protected workspace `.git` remains unavailable for in-place initialization.

## 2026-12-08 01:19 +05:00 · Release handoff

- **Phase 8 commit.** Packaged and verified 1.0.0 in `d515caacd68e24c8bd3a5bc1f049afe3515f73c5`.
- **Final artifact checks.** The rebuilt ZIP passed checksum, extraction, and isolated installation and verification from the extracted copy. Its SHA-256 is `7f4ce69d681c7ff7961a0edbf83c67f9e5c1b54fc58dabe9843cb20577974c89`.
- **Git history.** Exported `dist/desktop-privacy-development.bundle` because this checkout’s local `.git` directory is mounted read-only. `git bundle verify`, an offline clone, and `git fsck` verified the full `main` history and a clean checkout. To start with ordinary Git metadata, clone this bundle into a new directory. This status-only entry records the preceding implementation commit without embedding its own hash.
- **Live desktop and completion.** The final read-only probes still report Nemo autostart `true` and layout `'true::false'`, matching the initial audit. Implementation and private packaging are complete. Definition-of-completion items for manual Cinnamon acceptance, screenshots and owner license approval remain open. No public submission or release has been made.

## 2026-12-08 01:44 +05:00 · Phase 6/8 follow-up · Cinnamon 6.6.9 panel initialization fix

- **Live result reported by the owner.** On Linux Mint 22.3 with Cinnamon 6.6.9, the catalog entry appeared but the first panel add failed. Looking Glass reported `Unrecognized parameter "can_focus"` during `main()` and subsequent applet creation and import errors.
- **Cause and compatibility review.** `applet.js` passed `can_focus` as a `PopupMenuItem` option. Installed `popupMenu.js` lines 101–130 lists the options and derives actor focusability from `reactive`. Installed `misc/params.js` lines 17–26 rejects unknown options. Stock applets use `reactive: false` for informational rows. Checked the `TextIconApplet` constructor, orientation options, default action constructor, context menu finalization, and icon and label setters against installed Cinnamon. The Cinnamon and Muffin GI typelibs confirmed that the panel actor’s focus and accessibility methods are valid.
- **Fix.** Removed the unsupported option and kept `reactive: false`, which already makes the status row non-interactive and non-focusable. The toggle action retains Cinnamon’s focusable defaults. Updated `CHANGELOG.md` and `docs/TESTING.md` and kept version 1.0.0 for this replacement private build.
- **Regression and verification.** Updated `tests/applet.js` to use Cinnamon’s installed parameter parser with the popup item constructor defaults. The test reproduced the exact error before the code fix. After the fix it verified applet construction and both menu rows’ focus behavior. The full `scripts/verify.sh` suite, standalone JavaScript syntax checks, Git whitespace checks, archive integrity, checksum, and isolated tests from the extracted ZIP passed. The applet-filtered journal exposed no records and the live display was unavailable from this sandbox.
- **Artifacts and next step.** Rebuilt `dist/desktop-privacy-1.0.0.zip` and its checksum. SHA-256 is `e8a4d33a4744ad4955029fe8895e999c2e54c534d6806be1099913ab17007f5b`. Live panel acceptance remains pending owner confirmation after removing the failed entry, installing the rebuilt ZIP, and checking the panel, menu, visibility toggle and new Looking Glass entries.

- **Fix commit.** `422eb7afd72d61f687c10e96957c226ba17e8acc` follows the existing development history. The refreshed local bundle includes the fix.

## 2026-12-08 01:57 +05:00 · Live acceptance update and release verification

- **Prior checkout.** `a2666a90800f1d21ce89971140c759e30e11df34` contained the Cinnamon 6.6.9 compatibility fix and its status record.
- **Owner-confirmed results.** Asad Bilal reported a successful retest on Linux Mint 22.3 with Cinnamon 6.6.9. The applet loaded on the panel, the panel icon worked, desktop icons could be hidden and restored, status text and icon-only mode worked, and the settings interface opened. This resolves the panel-startup failure in the preceding entry.
- **Documentation and review.** Updated `docs/TESTING.md`, `docs/RELEASING.md`, `README.md`, and `CHANGELOG.md` to reflect the exact confirmation. Reviewed the Cinnamon initialization, Gio setting reads and writes, shortcut and signal cleanup, and user-local installation and packaging paths. The applet, scripts, tests, and version 1.0.0 are unchanged.
- **Remaining manual checks.** Clean-account ZIP installation, initial-state detection and repeatability, wallpaper/open-window behavior, external synchronization and tooltips, context-menu and keyboard behavior, shortcuts and notifications, live desktop file safety, themes and panel sizing, removal and session persistence, multi-monitor restore, update and uninstallation, unsupported settings, process lifetime, and logs are tracked in `docs/TESTING.md`. Screenshots and license approval remain open separately.
- **Verification.** `node --check`, `./scripts/verify.sh`, and Git whitespace checks passed. The applet-filtered journal exposed no accessible records. Rebuilt the 22-member private ZIP, checked its SHA-256 and archive integrity, and reran the isolated suite from the extracted archive. A byte and permissions comparison with the previous ZIP showed only the four updated documentation files changed.
- **Artifact and status.** `dist/desktop-privacy-1.0.0.zip` has SHA-256 `d45b267ebecab899a744d6079ac2bf4c79b6ca93d080134ec095f923a603fd31`. Core live behavior is confirmed. Remaining live checks and release prerequisites are still open. This build remains private.
- **Acceptance record commit.** `c9d31fe417553132a6e6c19c8239745d4815add9`. The local Git bundle preserves this commit and the prior development history.

## 2026-12-08 02:15 +05:00 · Uninstall and settings reset verification

- **Prior checkout.** `7fa78e919c0b211ee78e0ed9e1bdd6a0ad233a62` contained the core live acceptance record.
- **Owner-confirmed results.** Normal uninstallation and reinstallation succeeded on the live desktop and preserved user preferences. Recorded this in `docs/TESTING.md`, `docs/RELEASING.md`, and `CHANGELOG.md`.
- **Uninstallation.** Normal preference preservation was already implemented. `scripts/uninstall.sh` previously exposed complete removal through `--purge-config`; it now accepts `--purge` with the same behavior. The config deletion list is the exact single-instance UUID file in Cinnamon’s current and legacy applet locations. The script refuses symbolic links at the applet file and Cinnamon path components, checks for an active applet before purging, and removes applet-specific directories only when empty. Any explicit icon restoration runs first.
- **Reset.** Installed Cinnamon 6.6.9’s `xlet-settings.py` provides **More options → Reset to defaults**, and `JSONSettingsHandler.reset_to_defaults()` updates stored values and notifies the applet. `applet.js` now binds `restore-layout` through `AppletSettings`, so clearing that preference takes effect immediately alongside the three visible options. The user's current Nemo layout is maintained until a separate toggle or layout change. Updated the README and architecture with the two uninstall paths and reset procedure.
- **Verification.** Before the fix, a new controller case reproduced the stale monitor layout after reset. The case now passes using simulated setting updates and Gio’s memory backend. Cinnamon’s installed JSON settings handler also reset all four customized values and sent its update callback in an isolated fixture. `tests/lifecycle.sh` passed with both purge spellings, normal reinstall preservation, active-entry checks, config file and path symlink refusals, and unrelated files preserved. The full verification suite, syntax and Git whitespace checks, ZIP integrity, checksum and isolated tests from the extracted package passed.
- **Status and next step.** The owner confirmed the normal lifecycle. Live use of `--purge` and the native reset menu, live update and icon restoration during uninstall remain pending. The other open checks and release prerequisites remain tracked in `docs/TESTING.md` and `docs/RELEASING.md`.
- **Artifact.** Rebuilt the private 1.0.0 ZIP and checksum. The ZIP digest is `eaec23a3f8e8bf1c8c08623db0b7783b21c81c0324b19662d81edf902f8a098f`.
- **Verification commit.** `5e5a3e7955833b0d313d5627047221d4dbb19733`. The updated local bundle includes the change and prior development history.

## 2026-12-08 02:32 +05:00 · Live uninstall acceptance and package refresh

- **Prior checkout.** `f0e7fa8cc753438d70396173891d62cfca41e627` contained the purge and settings reset changes and their isolated verification record.
- **Owner-confirmed results.** Normal uninstall and reinstall preserved user preferences. Complete removal with `--purge` removed the previous preferences, and a fresh install loaded the defaults. The applet remained functional after reinstallation. This closes the live purge and fresh-default checks from the preceding entry. Native reset from the settings menu still has a separate live check.
- **Scope and decisions.** Updated `docs/TESTING.md`, `docs/RELEASING.md`, and `CHANGELOG.md`. Source review against the prior commit confirmed no changes to the applet, scripts, or tests. Kept version 1.0.0 for private verification.
- **Verification.** The source worktree passed `./scripts/verify.sh` and Git whitespace checks. Rebuilt the 22-file ZIP, verified SHA-256 and archive integrity, and reran the isolated verification suite from the extracted ZIP. Comparing member contents and permissions against the prior archive showed changes only in the three updated documentation files.
- **Release blockers.** The remaining live checks are listed in `docs/TESTING.md`, including the native reset menu, clean-account ZIP install, in-place update, `--restore-icons`, and the outstanding panel, settings integration and runtime checks. Distribution license approval and screenshots are pending. A Cinnamon Spices submission also requires the confirmed GitHub author account and official validation. Publication requires owner authorization.
- **Artifact.** `dist/desktop-privacy-1.0.0.zip` and its checksum are ready for private use. The ZIP digest is `d1646a8b1c48b05e04124e0b37793d4f02a4917ca6d678de33e563d1e6f1aedd`.
- **Acceptance record commit.** `ddf8409bdc19b6b017358c63e8b8c447d7870440`. The refreshed local Git bundle includes this commit and prior history.

## 2026-12-08 · Shortcut auto-repeat fix

Cinnamon 6.6.9 registers shortcuts through Muffin’s three-argument custom keybinding API, which has no repeat-suppression option. Muffin exposes the callback’s event argument as an opaque pointer. Its X11 backend marks repeated keypresses, and Clutter makes the event available during synchronous dispatch. The callback now checks `Clutter.get_current_event().get_flags()` for the repeat flag before toggling. Separate presses use the same toggle action without a delay. [Cinnamon keybinding manager](https://github.com/linuxmint/cinnamon/blob/6.6.9/js/ui/keybindings.js#L256-L292), [Muffin callback signature](https://github.com/linuxmint/muffin/blob/6.6.3/src/meta/prefs.h#L492-L505), [Clutter dispatch](https://github.com/linuxmint/muffin/blob/6.6.3/clutter/clutter/clutter-main.c#L2014-L2034), [Muffin X11 repeat handling](https://github.com/linuxmint/muffin/blob/6.6.3/src/backends/x11/meta-seat-x11.c#L1663-L1681).

The isolated controller test reproduced the repeated toggle with the previous callback and passed after the fix. It exercises normal and modal shortcut dispatch, continued holds, rapid deliberate taps, and notification counts. The owner subsequently confirmed the shortcut fix in the live retest recorded below.

## 2026-12-08 · Live acceptance retest and package refresh

The owner reported the additional live passes in the acceptance checklist. Recorded the results in the testing guide, changelog, and release notes. The source verification suite and Git whitespace checks passed. The rebuilt private 1.0.0 ZIP passed checksum and archive integrity checks, and the isolated verification suite passed from a fresh extraction. [Acceptance checklist](TESTING.md#manual-acceptance-on-cinnamon)

## 2026-12-08 · MIT licensing and release candidate verification

- **License audit.** Reviewed the applet code, scripts, tests, metadata, and original icon assets against the Git history and release inventory. Cinnamon has no dedicated license field in the reviewed metadata documentation, so the supported applet description carries the MIT notice. The ZIP bundles the project’s software and uses the platform’s separately installed dependencies.
- **Screenshots.** The privacy audit compared both private screenshots’ paths and blob IDs against all reachable Git history and their SHA-256 hashes against the inspected ZIP contents. The candidate excludes the full desktop captures because their wallpaper and launcher artwork have separate terms. The source README retains its illustrations.
- **Verification.** The source and extracted ZIP passed the full isolated suites. Source Git whitespace, the ZIP checksum, package inventory, MIT notice, and packaged README links passed. Rebuilding the ZIP from the extracted candidate produced the same bytes and checksum.
- **Git recovery.** `.git` is an empty, read-only tmpfs mount in the development workspace. A fresh writable checkout restored from the local development bundle preserves the saved refs and history. The private release guide records the migration steps.

## 2026-12-08 · GitHub publication preparation

- **Publication history.** The writable publication checkout starts with a single reviewed 1.0.0 snapshot. The original development bundle retains all 24 commits and was verified against its pre-audit checksum.
- **Privacy and licensing.** The source tree, Git history, and release ZIP were checked for known screenshot bytes, credential patterns, private contact details, and personal file paths. The only bundled images are the four original project icons. The MIT notice and applet payload match the audited development candidate.
- **Verification.** The source and extracted ZIP passed the isolated suite. The archive rebuilt byte-for-byte from its extracted contents. The ZIP checksum, archive inventory, and local documentation links and anchors were verified.
- **Compatibility.** Panel keyboard navigation, physical multi-monitor rendering and restoration, and a clean-account install of the publication ZIP remain unverified. The broader platform limits are recorded in the testing guide. [Compatibility record](TESTING.md#unverified-compatibility)

## 2026-12-08 · GitHub publication preflight

- **Target.** Asad Bilal approved publication of Desktop Privacy 1.0.0 to the public GitHub repository `ajxtechofficial/desktop-privacy`. The local `v1.0.0` tag identifies the reviewed release snapshot.
- **Verification.** The public checkout and release ZIP passed the final privacy and license review, the isolated verification suite, and checksum and archive integrity checks. The private development bundle matched its recorded checksum.
- **Publication status.** GitHub CLI selected the requested account, but its API connection failed. The account login and repository name availability could not be verified. Repository creation, push, release creation, and public download verification remain pending.

## 2026-12-08 · GitHub publication confirmed by the owner

- Asad Bilal confirmed that `ajxtechofficial/desktop-privacy` is public and contains the reviewed source, the pushed `v1.0.0` tag, and the published release. He confirmed that both release assets were uploaded and that the local checksum passed. [GitHub repository](https://github.com/ajxtechofficial/desktop-privacy) · [v1.0.0 release](https://github.com/ajxtechofficial/desktop-privacy/releases/tag/v1.0.0)
- Added the public installation links and verified the local release assets and private bundle against their existing checksums. The public documentation update leaves the release tag and assets in place. The public checkout excludes the private screenshots and development bundle.

## 2026-12-08 · Cinnamon Spices submission staged

- Reviewed the current Spices submission guide, contribution rules, review guidance, and validator. The staged listing uses `desktop-privacy@ajxtech` and the confirmed author handle `ajxtechofficial`. The MIT notice accompanies the installed payload. Its code, metadata, settings schema, and original icons match the GitHub tag byte for byte.
- The staged payload passed JavaScript syntax, Gio visibility, and applet controller checks. The official validator succeeded on a disposable copy with a test PNG and reported the missing capture in the actual staging directory. The staging checkout contains no test or private screenshot.
- Prepared copyright-safe capture instructions, the PR title and body, and commands for the owner’s normal terminal. The real screenshot, fresh upstream UUID check and validation, and submission approval remain outstanding. The compatibility record still applies. [Unverified compatibility](TESTING.md#unverified-compatibility)

## 2026-12-09 · Cinnamon Spices screenshot review

- Reviewed a new 1920 × 1080 PNG. It shows the crossed-out eye and **Hidden** label on a plain desktop. The file contains no personal filenames, account details, or identifying metadata. The full-width panel includes third-party launcher artwork and the clock.
- The official validator passed on a temporary copy. The original capture was preserved and kept outside the submission directory. The final capture needs to show the applet without the unrelated panel artwork. The upstream UUID check and approval to submit remain outstanding.

## 2026-12-09 · Cinnamon Spices screenshot staged and validated

- Staged the owner-approved lossless 94 × 42 PNG crop showing the crossed-out eye and **Hidden** status. The crop retained the source pixels and contains no visible personal information or third-party artwork. The original PNG’s checksum is unchanged.
- The official validator passed on the completed submission directory. GitHub access from this session could not confirm whether the UUID exists in current upstream `master`. The submission commands include that check and a validator rerun before the fork and pull request.
- The existing compatibility record applies. The published v1.0.0 tag and release assets and the private development bundle were left intact. [Unverified compatibility](TESTING.md#unverified-compatibility)

## 2026-12-09 · Cinnamon Spices submission confirmed by the owner

- Asad Bilal confirmed that `desktop-privacy@ajxtech` was available upstream and that the official upstream validator passed without errors.
- The owner confirmed that the fork was created, branch `add-desktop-privacy` was pushed with submission commit `11906ec03`, and the pull request was opened successfully. Submission is complete and maintainer approval is pending. [Pull request #9432](https://github.com/linuxmint/cinnamon-spices-applets/pull/9432)

## 2026-12-09 · Discoverability and GitHub Pages review

- Improved the README’s download path, task headings, compatibility summary, and FAQs. The discoverability audit records the proposed repository description and topics, search query map, channel promotion plans, and launch checks. [Discoverability audit](DISCOVERABILITY.md)
- Prepared a static product page in `site/` with canonical and Open Graph metadata, accurate software structured data, a sitemap, and crawler guidance. The GitHub Pages workflow runs only when manually selected on the main branch.
- This work is ready for local review. Live GitHub About fields, browser rendering, and deployment could not be verified in this session. Cinnamon Spices maintainer approval is pending. [Pull request #9432](https://github.com/linuxmint/cinnamon-spices-applets/pull/9432)

## 2026-12-09 · Discoverability publication preflight

- The owner authorized publishing the README and Pages changes. GitHub API access, Git remote lookup, and the Pages hostname were unavailable from this session. The push, About updates, Pages deployment, and live verification remain pending.
- Added normal-terminal commands for a fast-forward public-branch push, About updates, a manual Pages deployment, and live verification against the reviewed site files and release checksum. [Publication commands](DISCOVERABILITY.md#publish-and-verify-from-a-normal-terminal)
