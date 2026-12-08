# Releasing Desktop Privacy

The published [v1.0.0 release](https://github.com/ajxtechofficial/desktop-privacy/releases/tag/v1.0.0) provides the [installation ZIP](https://github.com/ajxtechofficial/desktop-privacy/releases/download/v1.0.0/desktop-privacy-1.0.0.zip) and [SHA-256 checksum](https://github.com/ajxtechofficial/desktop-privacy/releases/download/v1.0.0/desktop-privacy-1.0.0.zip.sha256). Build future candidates from the source for the intended version.

## Build and verify a release candidate

1. Run the verification suite and packaging script from the repository root.

   ```bash
   ./scripts/verify.sh
   ./scripts/package.sh
   (cd dist && sha256sum -c desktop-privacy-1.0.0.zip.sha256)
   unzip -t dist/desktop-privacy-1.0.0.zip
   ```

2. Run the [clean-account installation procedure](TESTING.md#clean-account-zip-installation) with the candidate ZIP and record the results against its checksum. See the [compatibility record](TESTING.md#unverified-compatibility) for outstanding tests.
3. Attach the verified ZIP and checksum to the release for the matching version. Keep published tags and release assets fixed.

The packaging script uses an explicit file list covering the applet, its original icons, the MIT notice, the public documentation, and the shell and test files. GitHub Pages uses a separate file list for the website and its web assets.

## License audit

Desktop Privacy and its original applet icons use the MIT License. Cinnamon, Nemo, and the other runtime dependencies are installed separately and retain their upstream licenses. Include the MIT notice when redistributing the standalone applet. [License](../LICENSE)

## Cinnamon Spices submission

Submission is complete and maintainer approval is pending. [Pull request #9432](https://github.com/linuxmint/cinnamon-spices-applets/pull/9432)
