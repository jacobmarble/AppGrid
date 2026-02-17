# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

AppGrid is a macOS window manager with Vim-like hotkeys, written in Objective-C. It runs as a menu bar app (LSUIElement) and uses the macOS Accessibility API (AXUIElement) to move/resize windows along a configurable screen grid. Licensed GPL-3.0.

## Build Commands

```bash
# Build the app and create release archives (.tgz and .zip)
make release

# Clean build artifacts
make clean
```

The build uses `xcodebuild clean build -scheme AppGrid` under the hood. Tests run via `xcodebuild test -scheme AppGrid -destination 'platform=macOS'`.

## Versioning

Version is stored in `AppGrid/AppGrid-Info.plist` (both `CFBundleShortVersionString` and `CFBundleVersion`). The `version.sh` script auto-increments based on conventional commit prefixes:
- `fix:*` → patch bump
- `feat:*` → minor bump (resets patch)
- `BREAKING CHANGE:*` → major bump (resets minor and patch)

## Architecture

All classes use the `SD` prefix. The app is structured around class methods (no instance-based singletons for the core logic).

**SDAppDelegate** — App entry point. Sets up the status bar item, loads default preferences from `AppGrid/defaults.plist`, initializes accessibility monitoring, and calls `[SDGrid setup]`.

**SDGrid** — Central coordinator. Registers global hotkeys via ShortcutRecorder (SRGlobalShortcutMonitor) and maps each to a window operation (move, grow, shrink, focus, maximize, screen navigation). All methods are class methods. Directional window focus uses angle/distance scoring from window midpoints.

**SDWindow** — Wraps `AXUIElementRef` for window manipulation. Handles frame get/set via Accessibility API, grid coordinate conversion, screen detection (by largest intersection area), and multi-monitor movement. The grid is N columns × 2 rows, where N is the user-configurable width (`[SDPreferences width]`).

**SDPreferences** — Thin wrapper over `NSUserDefaults` for grid width and window margin settings.

**SDAccessibility** — Monitors macOS accessibility permission state.

**SDPreferencesWindowController** — Preferences UI with SRRecorderControl controls for hotkey recording, bound to NSUserDefaults via NSValueBinding.

## Key Implementation Details

- Grid system: screen divided into `width` columns × 2 rows. Window positions are stored/manipulated as grid coordinates (CGRect with integer-ish values), then converted to pixel frames.
- Screen coordinate conversion: macOS flips Y-axis between NSScreen and AXUIElement. `realFrameForScreen:` handles this by converting relative to the primary screen.
- Window margins: optional pixel inset applied via `NSInsetRect` when positioning windows on the grid.
- Default hotkeys stored as ShortcutRecorder dictionary format (`keyCode` + `modifierFlags`) in `AppGrid/defaults.plist` (binary plist).

## CI/CD

- **build.yml**: Runs `make release` on every push.
- **pre-release.yml**: On push to `master`, runs `version.sh` to bump version, auto-commits, builds, and creates a GitHub prerelease tagged `latest`.
