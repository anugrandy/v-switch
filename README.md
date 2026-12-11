# V-Switch

An inverted-triangle Alt+Tab window switcher for **KDE Plasma 6**.
QML only: no C++, no KWin patching.

![V-Switch](screenshots/v-switch-github-preview-1280x640.png)

## Features

- Open windows are cells of a triangular ring; the cells always fill the ring, whether you have 2 windows or 20
- Real app icons from your icon theme; unselected icons are dimmed so the current one stands out
- Live window preview in the center, with the app name, and the window title below
- Accent color per app (default), one fixed color, or your Plasma accent color
- Window-count badge when an app has several windows
- Transparent (adjustable opacity) or nearly solid background
- Mouse: click a cell to activate it. Hover and scroll selection are available as options
- Keys: arrows, `1`-`9` and `0` jump to a window (if your session delivers them to the switcher)
- Follows Plasma's animation settings

## Install

From the KDE Store: **System Settings > Window Management > Task Switcher > Get New Task Switcher**, then select **V-Switch**.

Manually:

```bash
unzip v-switch-0.1.0.zip
kpackagetool6 --type KWin/WindowSwitcher --install v-switch
```

Then open **System Settings > Window Management > Task Switcher**, pick **V-Switch** and press Apply.

Upgrade: `kpackagetool6 --type KWin/WindowSwitcher --upgrade v-switch`
Remove: `kpackagetool6 --type KWin/WindowSwitcher --remove org.anugrandy.vswitch`

If a new version does not show up, log out and back in.

## Settings

There is no settings page yet. Edit the options at the top of `contents/ui/Theme.qml`, then upgrade the package.

| Option | What it does |
| --- | --- |
| `transparentMode`, `bgOpacity` | Transparent or nearly solid background, and how transparent |
| `accentMode`, `fixedAccent` | `"app"` (per-app colors), `"fixed"` (one color) or `"plasma"` |
| `mouseClick`, `mouseHover`, `mouseWheel` | Choose how the mouse works |
| `idleOpacity` | How dim the unselected icons are |
| `iconOverrides` | Force an icon for windows where KWin reports the wrong one |
| `handleKeys` | `false` = ignore all keys in QML (KWin only) |

The installed copy lives in `~/.local/share/kwin/tabbox/org.anugrandy.vswitch/`.

Note: QML cannot blur the desktop behind a custom-shaped window, so the background is a semi-transparent dark glass with a soft highlight, not a real blur.

## Troubleshooting

```bash
journalctl -b | grep -i tabbox
```

## Compatibility

Developed on Plasma 6.7 (Wayland). X11, multi-monitor and other Plasma versions are untested: reports are welcome.

## License

GPL-3.0-or-later. See [LICENSE](LICENSE).
Author: anugrandy. Donations: https://saweria.co/anugrahndy
