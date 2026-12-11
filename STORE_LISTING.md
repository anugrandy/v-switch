# KDE Store listing

**Title:** V-Switch
**Category:** KWin Switching Layouts
**Short description:** An inverted-triangle Alt+Tab window switcher for KDE Plasma 6.
**Tags:** alt-tab, triangle, plasma-6, task-switcher, glass
**License:** GPL-3.0-or-later (GPLv3)
**Source:** https://github.com/anugrandy/v-switch
**Version:** 0.1.0

**Description:**
Replace the list with a triangle. V-Switch shows your open windows as cells of an inverted triangular ring, with real app icons, a live preview in the center and the window title below. The selected window gets a soft accent-colored cell while the other icons fade back, so you always see where you are. The ring grows with your windows: 2 windows give two big cells, 20 windows give twenty small ones. Pick per-app accent colors, one fixed color or your Plasma accent color, and a transparent or nearly solid background. Works with the normal Alt+Tab shortcuts, the arrow keys, number keys and mouse click.

**Install:** System Settings > Window Management > Task Switcher > Get New Task Switcher, then select V-Switch.

**Settings:** Edit the options at the top of contents/ui/Theme.qml (accent mode, opacity, mouse options), then upgrade the package.

**Notes:**
- QML cannot blur the desktop behind a custom-shaped window, so the background is a semi-transparent dark glass, not a real blur.
- Developed on Plasma 6.7 (Wayland). X11 and multi-monitor are untested.

**Credits:** Created by anugrandy. Donations welcome: https://saweria.co/anugrahndy
