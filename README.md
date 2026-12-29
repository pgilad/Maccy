<p align="center">
  <img src="Resources/AppIcon.iconset/icon_128x128@2x.png" width="128" height="128" alt="Maccy app icon">
</p>

<h1 align="center">Maccy</h1>

<p align="center">A fast, private clipboard manager for macOS.</p>

<p align="center">
  <a href="#install">Install</a> ·
  <a href="#features">Features</a> ·
  <a href="#keyboard">Keyboard</a> ·
  <a href="#privacy">Privacy</a>
</p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/panel-dark.png">
    <img src="docs/images/panel-light.png" width="800" alt="The Maccy panel. A search for “deploy” highlights four items, and the preview shows the selected code snippet.">
  </picture>
</p>

Maccy keeps everything you copy and brings it back in a few keystrokes. This fork of [p0deje/Maccy](https://github.com/p0deje/Maccy) is a rewrite with a two-pane panel, full-text search over a long history, and no third-party code.

## Install

Requires macOS 27.3 or later on Apple silicon. On first start, grant **System & App Protection Override** so Maccy can paste into other apps. If you allow only some apps, Maccy pastes into those and copies for the others.

### Download

1. Download `Maccy-<version>-arm64.zip` from the [latest release](https://github.com/pgilad/Maccy/releases/latest). Open it and move **Maccy** to **Applications**.
2. Open Maccy. macOS blocks the first start, because the app is not notarized. Go to **System Settings → Privacy & Security** and click **Open Anyway**.

To update, replace the app with a newer release. **Check for Updates…** in the menu bar menu tells you when a new release is out. All releases use the same signing certificate, so macOS keeps the **System & App Protection Override** permission.

### Build from source

Requires Swift 6.4 or later and the macOS 27.3 SDK. Install the Command Line Tools with `xcode-select --install`, or use Xcode 27.3 or later.

```fish
git clone https://github.com/pgilad/Maccy.git
cd Maccy
scripts/signing-identity.sh /path/to/gilad-peleg-local-signing.p12
make install            # build, sign, copy to /Applications and start
```

Import the shared `Gilad Peleg Local Signing` identity from your 1Password backup on each build Mac. Keychain asks for the backup password. `make signing-identity` checks that the identity is valid; it does not create another key. Reusing the identity keeps the app's signing identity stable across rebuilds.

Local builds require this identity by default. To use another identity, set `MACCY_SIGN_IDENTITY`. For an ad-hoc build, run `env MACCY_SIGN_IDENTITY=- make app`; CI uses this option explicitly.

The bundle ID is `com.giladpeleg.maccy`.

To update, run `git pull` and `make install`.

## Features

- Search everything you copy: text, rich text, links, colors, images and files. Search reads the whole item, ignores case and accents, and ranks the results.
- Find text in screenshots with on-device OCR.
- Preview the full item with its source app, size and copy times.
- Filter with <kbd>⌘P</kbd>, or type `type:image`, `app:slack`, `is:pinned`, `"exact phrase"` or `/regex/`.
- Press <kbd>⌘K</kbd> for every action: paste as plain text, edit, open, show in Finder, save image, pin or delete.
- Pin items to keep them on top and safe from cleanup.
- Keep history by age, item count or total size. Search stays fast with 100,000 items.
- Pause capture from the menu bar icon.

## Keyboard

| Key | Action |
| --- | --- |
| <kbd>⇧⌘C</kbd> | Open Maccy (change it in Settings) |
| <kbd>C</kbd> again, modifiers held | Select the next item, release to paste it |
| <kbd>↑</kbd> <kbd>↓</kbd> | Move the selection |
| <kbd>↩</kbd> | Paste into the active app |
| <kbd>⌘↩</kbd> | Copy only |
| <kbd>⌥↩</kbd> | Paste as plain text |
| <kbd>⌘1</kbd> – <kbd>⌘9</kbd> | Paste one of the first nine items |
| <kbd>⌘K</kbd> | All actions, with their shortcuts |
| <kbd>⎋</kbd> | Clear the search, then close |

Settings can swap <kbd>↩</kbd> and <kbd>⌘↩</kbd>. In a password field, macOS can block a shortcut that types a character, such as <kbd>⌥C</kbd> (ç). Use a shortcut with <kbd>⌘</kbd> or <kbd>⌃</kbd>.

## Privacy

- No telemetry and no auto-updater. The only network request is the update check: once a day, and when you choose **Check for Updates…**, Maccy asks the GitHub API for the latest release. It sends nothing about you or your history. To turn off the daily check, go to **Settings → About**. The app links only Apple frameworks.
- Copies that password managers mark as concealed are never read, and password managers are ignored by default.
- Copies that look like API keys, tokens or private keys are deleted after 15 minutes, or not saved at all.
- Nothing you copy goes to logs or notifications.
- The App Sandbox is on. History stays in the app container and out of Time Machine, and deleted items are overwritten in the database.

## About this fork

This fork started from [Maccy](https://github.com/p0deje/Maccy) by Alexey Rodionov and is now a rewrite on SQLite with a full-text index. It drops Sparkle auto-update, App Store prompts, copy notifications, App Intents, translations and all third-party Swift packages. Its bundle ID is `com.giladpeleg.maccy`, so it does not share data or permissions with upstream Maccy.

## Development

```fish
make test           # unit tests
make self-test      # capture, search and paste on a private pasteboard
make lint           # SwiftLint (brew install swiftlint)
make run            # debug build with a throwaway data folder
make readme-images  # render the screenshots above from the app's own views
```

Local builds and releases use the same `Gilad Peleg Local Signing` certificate. To set up release signing, import the shared backup on your Mac, then run:

```fish
scripts/configure-release-signing.sh /path/to/gilad-peleg-local-signing.p12
```

The script asks for the backup password, checks that the backup matches the certificate in your login Keychain and has a private key, then stores it in the GitHub `release` environment secrets. It limits that environment to `v*` tags. It does not create a certificate or change your local signing identity. Keep the backup in 1Password and use it on each build Mac.

To release, run `make self-test`, set the new version in `VERSION`, commit, and push a matching tag. GitHub skips the self-test while its runner has a macOS older than 27.3. The release workflow tests, builds and signs the app, then publishes the zip with build provenance. The release notes list the commits since the previous tag, without the `Release` commits.

```fish
echo 3.0.2 > VERSION
git commit -am "Release 3.0.2"
git tag -a v3.0.2 -m "Maccy 3.0.2"
git push origin main v3.0.2
```

## License

MIT. See [LICENSE](LICENSE).
