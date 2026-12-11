# Notch Prompter

[![CI](https://github.com/gRiverOS/notch-prompter/actions/workflows/ci.yml/badge.svg)](https://github.com/gRiverOS/notch-prompter/actions/workflows/ci.yml)

A teleprompter for macOS that hangs from the notch. Built for recording videos while talking to the camera: the text sits right below the lens.

![The panel scrolling a script under the MacBook notch](docs/demo.gif)

Available in English and Spanish.

## Install

With Homebrew:

```bash
brew install --cask gRiverOS/tap/notch-prompter
```

Or download the latest `NotchPrompter-<version>.zip` from [Releases](https://github.com/gRiverOS/notch-prompter/releases), unzip it and drag `Notch Prompter.app` to Applications.

The app is signed with a Developer ID and notarized, so it opens without warnings.

## First launch

The first time it runs, a welcome window tells you the app is live, shows the menu bar icon so you can find it, and lists the shortcuts. It is an ordinary window: close it whenever you like, and reopen it any time from **Show Welcome** in the menu bar.

An example script is loaded too, so the first time you press play there is something to read. Its opening lines give you the two shortcuts that matter most, including how to hide the panel if it is sitting over the menu bar icon. Replace it with your own text whenever you are ready; it is a normal script with nothing special about it.

If you already had a script saved before updating, none of this appears. An existing script is taken as proof you have been using the app and know your way around.

## Requirements

- macOS 14+
- Xcode 15+
- `brew install xcodegen`

## Build

```bash
xcodegen generate
xcodebuild build -project NotchPrompter.xcodeproj -scheme NotchPrompter -destination 'platform=macOS' -derivedDataPath DerivedData
open "DerivedData/Build/Products/Debug/Notch Prompter.app"
```

### A note on the two spellings

The product is **Notch Prompter**, with a space: that is the app in Applications and the name people read. The Xcode project, the scheme, the Swift module, the source folders and the release zip keep `NotchPrompter` without one, and so does the bundle identifier `cl.gustavo.NotchPrompter`.

That last one is not cosmetic. It is the `UserDefaults` key each user's script and speed are stored under, so renaming it would silently wipe every saved script. `BundleIdentityTests` fails if it ever moves.

## Tests

```bash
xcodebuild test -project NotchPrompter.xcodeproj -scheme NotchPrompter -destination 'platform=macOS'
```

## Shortcuts (global, with ⌃⌥)

| Shortcut | Action |
|---|---|
| ⌃⌥ Space | Play / pause |
| ⌃⌥ ↑ / ↓ | Speed +10 / -10 |
| ⌃⌥ R | Back to start |
| ⌃⌥ T | Show / hide panel |

The script is edited from the menu bar icon and saved automatically when the editor window closes.

The shortcuts need no permissions at all. See [How it works](#how-it-works) for why that is worth knowing.

## Languages

The interface follows your macOS system language. There is no setting to change inside the app.

| Language | Status |
|---|---|
| English | Source language |
| Spanish | Complete |

Translations live in `NotchPrompter/Resources/Localizable.xcstrings`, a String Catalog you can open in Xcode. To add a language, add its locale to the catalog, translate every key, then add the locale to `supportedLanguages` in `NotchPrompterTests/LocalizationTests.swift`. The test suite fails on any key left untranslated, so nothing ships half-localized.

## Icon

Both icons are drawn as SVGs in `Design/`: `AppIcon.svg` for the app and `MenuBarIcon.svg` for the menu bar. The menu bar one is a template image, so macOS recolors it for the light bar, the dark bar and the highlighted state. After editing either SVG, regenerate the PNGs and commit them alongside the source:

```bash
scripts/make-icon.sh
```

Requires `brew install librsvg`.

## Release (maintainers)

Requires a Developer ID Application certificate, a `notarytool` keychain profile and an authenticated `gh` CLI. See the header of `scripts/release.sh` for the one-time setup.

```bash
scripts/release.sh <version>
```

It builds a Release binary, signs it with hardened runtime, notarizes and staples it, runs a Gatekeeper check, tags the version and publishes a GitHub Release with the zip attached. It then bumps the [Homebrew cask](https://github.com/gRiverOS/homebrew-tap) to the new version and sha256, and pushes it. Set `TAP_DIR` if your clone of the tap is not at `~/dev/personal/homebrew-tap`.

Versions follow [Semantic Versioning](https://semver.org).

## How it works

A few decisions worth knowing before reading the code.

**The panel is a non-activating `NSPanel`** above the status bar level, joined to all Spaces and marked as full-screen auxiliary. That is what lets it stay visible over an app in full screen while never taking focus from whatever you are recording in. It ignores mouse events entirely, since it has nothing to click.

**The shortcuts are Carbon `RegisterEventHotKey`**, not an event tap. The difference matters to the person installing it: an event tap would make macOS demand Accessibility access, which means handing an app the ability to read every keystroke. `RegisterEventHotKey` only asks to be told when one specific combination is pressed, so the app needs no permission prompt at all.

**The scroll engine owns no clock and no storage.** It takes a frame source and a settings store as protocols, so the tests drive it tick by tick and assert on real behaviour instead of waiting on a display link. That is why the timing, the speed clamping and the stop-at-the-end are covered by fast unit tests rather than by watching the screen.

**The suite covers the parts that break quietly:** the geometry that places the panel on a notched screen and on an external one, the engine's state transitions, the preference round trip, that every interface string is translated in both languages, that the icon assets match the sizes they declare, and that the bundle identifier never changes, because it is the key the saved script lives under.

**Releases are signed, notarized and stapled** by `scripts/release.sh`, which also refuses to ship a build carrying a debug entitlement and bumps the Homebrew cask. The CI badge above runs the suite on a clean macOS runner.

## License

MIT. See [LICENSE](LICENSE).
