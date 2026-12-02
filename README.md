# MidClick

Middle click for the Mac trackpad. Tap with three fingers, Option-click, or press a shortcut, and MidClick sends a real middle-button click at the cursor. Open links in a new tab, close tabs, paste on Linux-style terminals, pan in CAD.

<p align="center"><img src="Resources/icon.png" width="128" alt="MidClick icon"></p>

## Ways to middle click

| Trigger | Default | Needs |
| --- | --- | --- |
| **Tap with three fingers** | On | A trackpad |
| **Hold a modifier and click** | Option-click (or Control, Command, Shift) | |
| **Keyboard shortcut** | ⇧⌘M, rebindable | |

All three are in **Settings**, which opens from the menu bar icon. You can also pause MidClick from the menu, and turn on **Open at login**.

## Install

Download `MidClick-x.y.z.dmg` from [Releases](https://github.com/sidkhuntia/midclick/releases), drag MidClick to Applications and open it.

The build is signed ad hoc, not notarized, so the first time macOS will refuse to open it: right-click the app, choose **Open**, then **Open** again. Or build it yourself (below).

### Allow Accessibility

macOS only lets an app send clicks after you allow it. MidClick asks on first launch, or open **System Settings → Privacy & Security → Accessibility** and switch MidClick on. It starts working a second later, with no restart. The menu bar icon shows a warning triangle until then.

### If a three-finger tap shows a dictionary popup

That is macOS's own gesture. Turn it off in **System Settings → Trackpad → Point & Click → Look up & data detectors** (or set it to Force Click).

## Privacy

MidClick reads touches only to tell a three-finger tap from a swipe. It stores nothing, records nothing, and makes no network connections.

## Build

```sh
swift test                       # unit tests for the tap detector and settings
swift run MidClick               # run from the terminal
scripts/build-app.sh 1.0.0 --dmg # universal MidClick.app and a DMG in ./dist
```

Requires macOS 13 and Xcode 15 or later.

## How it works

- `TapDetector` is a small state machine fed with touch frames. A tap is exactly three fingers that land within 120 ms of each other, move less than 4% of the pad, and lift within 350 ms. Four fingers, slow presses and swipes never fire.
- Touch frames come from Apple's private `MultitouchSupport` framework, loaded at runtime through a tiny C shim. That is also why MidClick is not on the Mac App Store, and why a future macOS could break the three-finger tap. The other two triggers use public APIs only.
- Option-click uses a `CGEventTap` that swallows the left click and posts a middle click in its place, including drags.
- The shortcut is a Carbon hotkey, so it needs no permission and the key press never reaches the frontmost app.

## License

MIT, see [LICENSE](LICENSE).
