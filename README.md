# World of Warplanes for Mac (unofficial)

A ready-made Mac app for running **World of Warplanes** on Apple Silicon Macs. It's a Wine wrapper (Sikarugir) with two engines and a launcher menu, so you don't have to set up Wine yourself.

> Unofficial fan project. Not made by, affiliated with, or endorsed by Wargaming. World of Warplanes is a trademark of Wargaming. The game itself is **not** included. You download it through Wargaming's own Game Center.

## Features

- **One app, one menu:** Play, Game Center and Settings. No Wine setup needed.
- **High FPS with d9mt:** Direct3D 9 goes straight to Metal (about 80 FPS on a MacBook Air M5 in Test Flight), with **macOS Game Mode** support.
- **Mouse fix:** the mouse doesn't slow down or get stuck while turning.
- **Power settings:** FPS cap (60 for a 60 Hz screen) and Low Power options in one easy text file.
- **Automatic engine switching** between the game and Game Center (installs and updates).
- **Built-in Game Center installer** with region choice (Asia, NA, EU).
- **Resolution matched to your screen** on every launch.
- **Low Power mode:** 30 FPS cap and lighter graphics by default, automatic on battery at 50% or less. All adjustable.
- **Safety checks:** won't run from the DMG, detects if the game is already running, and cleans up after a crash.

## Download

Get the latest DMG from **[Releases](../../releases)**.

## Install

1. Open the DMG and drag **WorldOfWarplanes** into **Applications**. It won't run from the DMG.
2. Open it from Applications. macOS will block it the first time because it isn't signed by a paid Apple developer account.
3. Go to **System Settings → Privacy & Security**, scroll down, and click **Open Anyway** next to WorldOfWarplanes.
4. In the menu, pick **Game Center**. Choose your region, then download and run the Game Center installer.
5. Install World of Warplanes in Game Center. When it's done, close Game Center, reopen the app, and pick **Play**.

## The menu

| Option | What it does |
|---|---|
| **Play** | Starts the game on the game engine. Resolution is matched to your screen. On battery at 50% or less, it starts in Low Power automatically. |
| **Game Center** | Switches to the Game Center engine and opens Game Center, which handles installs and updates. When everything has closed, it switches back to the game engine by itself. |
| **Settings…** | Play in Low Power, Power settings, Wrapper settings, Open the game folder. |

## Why two engines?

No single Wine build handles both well:

- **Game engine:** CrossOver 23.7.1 Wine with [d9mt](https://github.com/jdrly/d9mt) (Direct3D 9 → Metal, in one step). Runs the game fast.
- **Game Center engine:** Sikarugir Wine 10 with D3DMetal. Game Center's installer and updater need it.

The launcher swaps them automatically, so you never have to pick one.

## Power settings

**Settings… → Power settings** opens a text file with notes next to every line. Change the numbers, save, and they apply the next time you press Play:

- **normal_fps_cap:** FPS cap for normal play (0 = off; 60 suits a 60 Hz screen).
- **low_power_fps_cap:** FPS cap in Low Power mode (default 30).
- **low_power_auto_battery:** turn Low Power on automatically on battery at this % or less (default 50; 0 = never).
- **Low Power graphics:** one line per setting (render quality, shadows, foliage, clouds, water, post-effects, particles, motion blur, draw distance, detail level). 0 = highest quality, bigger = lower, or `keep`. Low Power only ever lowers a setting, and your own settings come back after the game closes.

The file lives in `~/Library/Application Support/World of Warplanes for Mac/`. Delete it to get the defaults back.

## Requirements

- Apple Silicon Mac (M1 or newer)
- macOS 14 Sonoma or newer
- About 30 GB free: about 3 GB for the app, plus about 25 GB for the game. More free space helps, because Game Center needs extra room while it downloads.

## Known issues

- **In fullscreen, don't switch apps or swipe to another desktop.** If you Cmd+Tab away or swipe between Spaces, the game minimizes, the same as many other fullscreen Mac games, like Minecraft Java. Stay in the game while you play, or use windowed mode if you need to switch apps.

## What's in this repo

The DMG is under Releases. This repo holds the readable source of the parts I wrote, so you can check exactly what the app does:

- `launcher/wowp-launcher.c`: the small app binary. It runs the menu script and then starts Wine. It's compiled so macOS Game Mode still works.
- `scripts/prelaunch.sh`: the menu, engine switching, Game Center install, and Low Power on battery.
- `scripts/display-sync.sh`: matches the game's resolution to your screen.
- `scripts/lowpower.py`: applies and restores the Low Power graphics settings.
- `scripts/power-settings-default.txt`: the Power settings file new players start with.
- `scripts/starter-preferences.xml`: default settings used on first run. No account data.
- `updater/Update to v3.command`: updates an installed v2, v2.1 or v2.2 app to v3 (d9mt, mouse fix and new menu scripts), so you keep your downloaded game.

Build the launcher:

```bash
clang -O2 -arch arm64 -arch x86_64 -mmacosx-version-min=14.0 -o launcher launcher/wowp-launcher.c
```

## Verify your download

Each release lists a SHA-256 checksum. Check it with:

```bash
shasum -a 256 "World of Warplanes for Mac v3.dmg"
```

## Credits

- [Sikarugir](https://github.com/Sikarugir-App/Sikarugir) wrapper
- Wine / CrossOver Wine (LGPL)
- [d9mt](https://github.com/jdrly/d9mt) by jdrly (fork of neo773/d9mt-v2): zlib license; its winemetal bridge is LGPL-2.1-or-later. License texts and source info ship inside the app in `Contents/Resources/Athena/d9mt/`.
- [DXVK](https://github.com/doitsujin/dxvk) and [MoltenVK](https://github.com/KhronosGroup/MoltenVK) (d9mt is built on DXVK's Direct3D 9 code)
- D3DMetal (Apple Game Porting Toolkit)

## Problems?

Open an **[Issue](../../issues)**. Say which Mac you have, your macOS version, and what happened.
