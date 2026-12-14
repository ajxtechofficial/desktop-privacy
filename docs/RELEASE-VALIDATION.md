# Desktop Privacy candidate validation

The live-tested candidate on `code-quality/applet-reliability` was `b2dd9bd0c97ca69c071299eb221e7ab6ad692ea8`. The installable ZIP had SHA-256 `aab7822d25a03efaefea9609487f0ee279f9f3d57736ae31d607d71d8fd49aae`. The desktop ran Linux Mint 22.3, Cinnamon 6.6.9, Nemo 6.6.3 and CJS 115.1 on X11.

## Live results on December 15, 2026

| Check | Result |
| --- | --- |
| Install and reload | The tester confirmed installation and Cinnamon reload. The installed applet payload matched the extracted ZIP byte for byte. Looking Glass recorded a successful applet load in 58 ms. |
| Hide and restore | The tester confirmed repeated hide and restore on the primary display. In the recorded session, all 24 effective Nemo layout readings matched direct dconf reads, including the initial reading. The two layouts observed were `true::false` and `false::false`. Autostart stayed enabled in those readings. |
| Shortcut and panel lifecycle | The tester confirmed shortcut operation and applet removal and re-addition. The monitor recorded Nemo desktop PID 2001 and no PID change during the observed interval. |
| Diagnostics | The applet-filtered Looking Glass monitor and the new X session log entries contained no applet warning or error during the recorded checks. Two Nemo-Share messages reported a missing Samba usershare directory. The user journal provided no additional matching Cinnamon entries. |
| Recovery | The installed applet and its preferences were archived before installation. Restoring that backup after installing the candidate in a temporary home reproduced the original applet and preference files. The backup checksum passed again after live testing. |

## Automated results

The source and extracted ZIP passed the isolated CJS/Gio, controller, module-loader, metadata, schema, icon and installer lifecycle checks. ESLint passed. The archive passed its checksum and integrity checks, and rebuilding from the extracted ZIP produced identical bytes. GNU gettext extraction matched all 31 catalog messages, and a temporary compiled translation was read through the applet domain.

## Outstanding verification

- Live accessibility, including panel focus traversal, keyboard activation from panel focus, context-menu navigation and screen-reader announcements.
- Icon placement and restoration on two or more physical monitors.
- A fresh-account graphical install and an actual rollback on the live desktop. The rollback rehearsal used a temporary home.
- Wayland, other platform versions, and long-running resource usage. The short monitor interval and isolated lifecycle tests cannot establish long-term memory behavior.
- Candidate-specific live checks beyond those recorded above, including logout/login persistence, shortcut auto-repeat and conflict handling, and notification behavior. The earlier 1.0.0 results are recorded separately in [Testing](TESTING.md).
- ShellCheck and Cinnamon's native catalog extractor were unavailable in the local environment. The Verify applet workflow runs both and records their results against the pushed SHA.
