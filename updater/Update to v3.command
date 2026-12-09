#!/bin/sh
# World of Warplanes for Mac: update an installed v2, v2.1 or v2.2 app to v3, keeping your game.
#  - d9mt: Direct3D 9 straight to Metal (much higher FPS)
#  - Power settings (FPS caps, Low Power options)
#  - mouse fix (from v2.1)
# Safe to run more than once. Makes backups first.

HERE="$(cd "$(dirname "$0")" && pwd)"
FILES="$HERE/v3 files"
echo "World of Warplanes for Mac: update to v3"
echo

APP="${WOWP_APP:-/Applications/WorldOfWarplanes.app}"
if [ ! -d "$APP" ]; then
  echo "Couldn't find $APP"
  echo "Drag WorldOfWarplanes.app onto this window and press Return:"
  read -r APP
  APP="$(echo "$APP" | sed "s/^'//; s/'\$//; s/ *\$//; s/\\\\ / /g")"
fi
SS="$APP/Contents/SharedSupport"
REG="$SS/prefix/user.reg"
ATH="$APP/Contents/Resources/Athena"
if [ ! -f "$REG" ] || [ ! -d "$ATH" ]; then
  echo "That doesn't look like the World of Warplanes app."; echo "Nothing was changed."; exit 1
fi
if pgrep -f "$SS" >/dev/null 2>&1; then
  echo "The game or Game Center is still running. Quit it, then run this again."
  echo "Nothing was changed."; exit 1
fi
for f in athena/prelaunch.sh athena/lowpower.py athena/power-settings-default.txt athena/d9mt/d3d9.dll \
         engine/i386-windows/winemetal.dll engine/x86_64-windows/winemetal.dll engine/x86_64-unix/winemetal.so; do
  [ -f "$FILES/$f" ] || { echo "Missing \"v3 files/$f\". Keep the whole folder from the zip together."; echo "Nothing was changed."; exit 1; }
done

# The game engine (CrossOver 23.7) is either active or parked while Game Center is in use.
ENG=""
for e in "$SS/wine" "$SS/engines/game"; do
  grep -qi "23\.7" "$e/version" 2>/dev/null && { ENG="$e"; break; }
done
if [ -z "$ENG" ]; then
  echo "Couldn't find the game engine inside the app. Nothing was changed. Please report this on GitHub."; exit 1
fi

fail() {
  echo "macOS didn't allow the change."
  echo "Go to System Settings > Privacy & Security > App Management, turn on Terminal, then run this again."
  exit 1
}

# 1) d9mt bridge into the game engine
for f in i386-windows/winemetal.dll x86_64-windows/winemetal.dll x86_64-unix/winemetal.so; do
  [ -f "$ENG/lib/wine/$f" ] && [ ! -f "$ENG/lib/wine/$f.bak-before-v3" ] && ! cmp -s "$ENG/lib/wine/$f" "$FILES/engine/$f" && cp "$ENG/lib/wine/$f" "$ENG/lib/wine/$f.bak-before-v3"
  cp "$FILES/engine/$f" "$ENG/lib/wine/$f" || fail
done

# 2) menu scripts and d9mt itself (Play copies d9mt next to the game)
for f in prelaunch.sh lowpower.py; do [ -f "$ATH/$f" ] && [ ! -f "$ATH/$f.bak-before-v3" ] && ! cmp -s "$ATH/$f" "$FILES/athena/$f" && cp "$ATH/$f" "$ATH/$f.bak-before-v3"; done
cp "$FILES/athena/prelaunch.sh" "$FILES/athena/lowpower.py" "$FILES/athena/power-settings-default.txt" "$ATH/" || fail
mkdir -p "$ATH/d9mt" && cp -R "$FILES/athena/d9mt/" "$ATH/d9mt/" || fail
chmod 755 "$ATH/prelaunch.sh"
echo "d9mt and the new menu: installed."

# 3) registry: use d9mt for the game only, plus the mouse fix
[ -f "$REG.bak-before-v3" ] || cp "$REG" "$REG.bak-before-v3" || fail
TMP="$REG.tmp-v3"
hasmac=0; grep -q '"UseConfinementCursorClipping"=' "$REG" && hasmac=1
hasdi=0;  grep -q '"MouseWarpOverride"=' "$REG" && hasdi=1
hasd3d=0; grep -q '^\[Software\\\\Wine\\\\AppDefaults\\\\WorldOfWarplanes.exe\\\\DllOverrides\]' "$REG" && hasd3d=1
awk -v hasmac=$hasmac -v hasdi=$hasdi -v hasd3d=$hasd3d '
  { sub(/\r$/, "") }
  /^\[/ { insec = ($0 ~ /^\[Software\\\\Wine\\\\Mac Driver\]/); if (insec) seenmac=1
          inapp = ($0 ~ /^\[Software\\\\Wine\\\\AppDefaults\\\\WorldOfWarplanes.exe\\\\DllOverrides\]/) }
  /"UseConfinementCursorClipping"=/ { print "\"UseConfinementCursorClipping\"=\"N\""; next }
  /"MouseWarpOverride"=/ { print "\"MouseWarpOverride\"=\"enable\""; next }
  inapp && /^"d3d9"=/ { print "\"d3d9\"=\"native,builtin\""; appd3d=1; next }
  inapp && /^$/ && !appd3d { print "\"d3d9\"=\"native,builtin\""; appd3d=1 }
  { print }
  insec && /^#time=/ && !hasmac { print "\"UseConfinementCursorClipping\"=\"N\""; hasmac=1 }
  END {
    if (inapp && !appd3d) print "\"d3d9\"=\"native,builtin\""
    if (!seenmac && !hasmac) { print ""; print "[Software\\\\Wine\\\\Mac Driver] 1764400000"; print "#time=1dc60feb5a94000"; print "\"UseConfinementCursorClipping\"=\"N\"" }
    if (!hasdi) { print ""; print "[Software\\\\Wine\\\\DirectInput] 1764400000"; print "#time=1dc60feb5a94000"; print "\"MouseWarpOverride\"=\"enable\"" }
    if (!hasd3d) { print ""; print "[Software\\\\Wine\\\\AppDefaults\\\\WorldOfWarplanes.exe\\\\DllOverrides] 1796000000"; print "#time=1dc60feb5a94000"; print "\"d3d9\"=\"native,builtin\"" }
  }
' "$REG" > "$TMP"
if [ $? -ne 0 ] || ! grep -q '"MouseWarpOverride"="enable"' "$TMP" || ! grep -q '"d3d9"="native,builtin"' "$TMP"; then
  rm -f "$TMP"; echo "Something went wrong with the settings file, so it wasn't changed. Please report this on GitHub."; exit 1
fi
mv "$TMP" "$REG" || { rm -f "$TMP"; fail; }
echo "Game settings: d9mt and mouse fix on."

echo; echo "Done! You're on v3. Start the game as usual."
