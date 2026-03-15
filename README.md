# DontSleep

<p align="center">
  <img src="app-icon.png" width="128" alt="DontSleep app icon">
</p>

A lightweight macOS menu bar app that prevents your Mac from going to sleep. Useful when running long tasks (AI jobs, downloads, builds, etc.) and you don't want the screen or system to sleep.

built 100% by Claude Code in mere minutes 🥰

## Screenshots

|            Sleep allowed            |             Sleep prevented             |
| :---------------------------------: | :-------------------------------------: |
| ![Sleep allowed](sleep-allowed.png) | ![Sleep prevented](sleep-prevented.png) |

## Features

- **One-click sleep prevention** — toggle from the menu bar
- **Menu bar only** — no dock icon, stays out of your way
- **Launch at Login** — optional, toggle from the menu
- **Native macOS** — uses IOKit power assertions (same mechanism as `caffeinate`)

## Requirements

- macOS 13.0 (Ventura) or later
- Apple Silicon (arm64)
- Xcode Command Line Tools (`xcode-select --install`)

## Build

```sh
chmod +x ./build.sh
./build.sh
```

The app bundle is output to `dist/DontSleep.app`.

## Run

```sh
open dist/DontSleep.app
```

A moon icon will appear in your menu bar. Click it to toggle sleep prevention — the icon changes to a coffee cup when active.

## Install

Copy the built app to your Applications folder:

```sh
cp -r dist/DontSleep.app /Applications/
```

For **Launch at Login** to persist across restarts, the app must be in `/Applications/`.

## Project Structure

```
DontSleep/
  Sources/
    main.swift                 # App entry point
    AppDelegate.swift          # Menu bar UI and actions
    SleepManager.swift         # IOKit sleep prevention logic
    LaunchAtLoginManager.swift # SMAppService login item management
  Resources/
    Info.plist                 # App bundle configuration
    AppIcon.icns               # App icon
scripts/
  generate-icon.swift          # Generates the app icon via Core Graphics
build.sh                       # Build script
```

## How It Works

When sleep prevention is enabled, the app creates an IOKit power assertion (`kIOPMAssertionTypeNoDisplaySleep`) that tells macOS to keep the display and system awake. This is the same mechanism used by the built-in `caffeinate` command. The assertion is released when you toggle it off or quit the app.
