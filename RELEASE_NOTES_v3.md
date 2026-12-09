# v3

**Download:** `World of Warplanes for Mac v3.dmg` (781 MB)
**SHA-256:** `17f858f3981479396c62a16e3d2f6298fdd83970e60ba55ab3bf54bf02f8b1bc`

## What's new in v3

- **Much higher FPS.** The game now uses **d9mt**, which turns Direct3D 9 straight into Metal in one step. Before, it went through DXVK, Vulkan and MoltenVK. On a MacBook Air M5 in Test Flight, that's about **80 FPS instead of 29–36**, with the same graphics settings.
- **Power settings notes:** each Low Power graphics line now says what it mostly loads: [C] CPU, [G] GPU or [R] memory.
- **FPS caps keep working** with d9mt (normal play and Low Power).

## All features

- **One app, with a menu:** Play, Game Center, and Settings. No Wine setup needed.
- **d9mt:** Direct3D 9 straight to Metal, for the best FPS on Apple Silicon.
- **Mouse fix:** the mouse doesn't slow down or get stuck while turning.
- **Power settings:** FPS caps and Low Power options in one easy text file (**Settings… → Power settings**).
- **Automatic engine switching.** Game Center gets the engine it needs for installs and updates, and the app switches back to the game engine when it's done.
- **Automatic Low Power** on battery (30 FPS cap and lighter graphics by default).
- **Resolution matched to your screen** on every launch.
- **Built-in Game Center installer** with region choice (Asia, NA, EU).
- **Safety checks:** it won't run from the DMG, it detects if the game is already running, and it cleans up after a crash.

## Already have v2, v2.1 or v2.2? Use the updater instead

The game is stored inside the app, so replacing your app means downloading the game again. Download `Update to v3.zip` instead, and keep your game:

1. Quit the game and Game Center.
2. Open the zip. Keep the **Update to v3** folder together.
3. **Right-click** `Update to v3.command` → **Open** → **Open**. (A normal double-click gets blocked the first time. If there's no Open button, go to **System Settings → Privacy & Security → Open Anyway**.)
4. Wait until it says **Done!**, then close the window and play.

If it says macOS didn't allow the change, go to **System Settings → Privacy & Security → App Management**, turn on **Terminal**, and run it again.

**SHA-256:** `2179cdf5d76184f023beb463cbe6590ea71ea457c30dcb24b714fd1ba087ef80`

## New install

Drag the app to Applications, open it, then go to **System Settings → Privacy & Security → Open Anyway**. Full steps are in the README.

## Known issues

- In fullscreen, don't switch apps (Cmd+Tab) or swipe to another desktop, or the game minimizes. Use windowed mode if you need to switch.
- d9mt is new. If you see crashes or graphics glitches, please report them on GitHub.

## Credits

d9mt by jdrly (github.com/jdrly/d9mt, a fork of neo773/d9mt-v2), zlib license; its winemetal bridge is LGPL-2.1-or-later. License texts and source info are inside the app in `Contents/Resources/Athena/d9mt/`.
