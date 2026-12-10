<p align="center">
  <img src="Resources/AppIcon.svg" width="128" height="128" alt="Vigil app icon">
</p>

<h1 align="center">Vigil</h1>

<p align="center">
  <b>Your Mac stays awake. Your status stays green.</b><br>
  A free, open-source menu bar app for macOS that keeps your Mac awake and keeps Microsoft Teams, Slack and similar apps from marking you Away.
</p>

<p align="center">
  <a href="https://github.com/edgonzalezg/vigil/releases/latest">Download</a> ·
  <a href="https://edgonzalezg.github.io/vigil/">Website</a> ·
  <a href="#build-from-source">Build from source</a>
</p>

<p align="center">
  <a href="https://buymeacoffee.com/edggdev"><img src="https://img.shields.io/badge/Buy%20me%20a%20coffee-support%20Vigil-000?logo=buymeacoffee&logoColor=white" alt="Buy me a coffee"></a>
</p>

<p align="center">
  <img src="docs/panel.webp" width="420" alt="Vigil's menu bar panel in dark mode, built with Liquid Glass">
</p>

## Features

| Module | What it does |
| --- | --- |
| **Awake** | Keeps the Mac awake for ∞, a preset duration, or until a set time. Add time with one click without starting over. Optionally lets only the display sleep. |
| **Presence** | After a chosen idle time, moves the pointer one pixel and back so chat apps keep you Available. |
| **App rules** | Stays awake automatically while chosen apps are open (for example Zoom, Keynote or OBS). |
| **Work hours** | Turns itself on and off on a weekly schedule. |
| **Shortcut** | <kbd>⌃</kbd><kbd>⌥</kbd><kbd>⌘</kbd><kbd>V</kbd> toggles Vigil from anywhere. |
| **Login item** | Opens at login and lives in the menu bar only. |

The panel uses macOS Liquid Glass, with an iOS 26–style draggable segmented control.

## Requirements

- macOS 26 Tahoe or later
- Apple silicon

## Install

1. Download `Vigil.zip` from the [latest release](https://github.com/edgonzalezg/vigil/releases/latest) and unzip it.
2. Move `Vigil.app` to `/Applications`.
3. The build is not notarized yet, so macOS blocks the first launch. Either right-click the app and choose **Open**, or run:

   ```bash
   xattr -dr com.apple.quarantine /Applications/Vigil.app
   ```

4. Click the eye in the menu bar.

### Accessibility permission

Presence needs **System Settings → Privacy & Security → Accessibility → Vigil**. macOS only lets an app post pointer events with that permission. Vigil does not read your screen, keystrokes or other apps. Without it, Vigil still keeps the Mac awake; only Presence stops working.

If you rebuild Vigil with a different signing identity, macOS treats it as a new app: remove the old Vigil entry from the Accessibility list and allow it again.

## How it works

- **Awake** holds an IOKit power assertion (`PreventUserIdleDisplaySleep` or `PreventUserIdleSystemSleep`), the same mechanism as the built-in `caffeinate` command. It is released when you turn Vigil off or quit.
- **Presence** posts a one-pixel round-trip `mouseMoved` event through Core Graphics when the system idle time passes your threshold. Chat apps read system idle time, so this keeps them Available. Asserting user activity through IOKit alone does not reset that idle time.
- **Settings** are stored as JSON in `UserDefaults` (`dev.edgonzalezg.vigil`).

## Privacy

Vigil has no account, no analytics and makes no network requests. See the [privacy page](https://edgonzalezg.github.io/vigil/privacy).

## Build from source

Requires Xcode 26 or later (Swift 6).

```bash
git clone https://github.com/edgonzalezg/vigil.git
cd vigil
swift test                       # run the unit tests
./scripts/bundle.sh              # build dist/Vigil.app
./scripts/bundle.sh --install    # build, copy to /Applications and launch
```

`bundle.sh` signs with the identity in `SIGN_IDENTITY`. If it is unset, it uses a local identity named **Vigil Local Signing** when one exists, and otherwise signs ad-hoc. A stable identity keeps the Accessibility permission across rebuilds; ad-hoc builds lose it every time.

To regenerate the app icon after editing `Resources/AppIcon.svg`:

```bash
swift scripts/render-icon.swift "$PWD"
iconutil -c icns .build/AppIcon.iconset -o Resources/AppIcon.icns
```

## Project layout

Vigil follows a hexagonal (ports and adapters) layout:

```
Sources/
  VigilDomain/          entities and ports (no frameworks)
  VigilApplication/     VigilEngine: decides when to hold the Mac awake and when to nudge
  VigilInfrastructure/  IOKit, Core Graphics, ServiceManagement, NSWorkspace, Carbon hotkey adapters
  Vigil/                SwiftUI app: DesignSystem (atoms, molecules) and Features (Panel, Settings)
Tests/
  VigilApplicationTests/
site/                   landing page (Astro, GSAP, Lenis)
```

## Website

```bash
cd site
pnpm install
pnpm dev        # http://localhost:4321/vigil/
pnpm build
```

The site deploys to GitHub Pages from `.github/workflows/pages.yml`.

## Support

Vigil is free. If it keeps you green, you can [buy me a coffee](https://buymeacoffee.com/edggdev).

## Contributing

Issues and pull requests are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE). Microsoft Teams and Slack are trademarks of their respective owners; Vigil is not affiliated with them.
