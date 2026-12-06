#!/bin/sh
# World of Warplanes for Mac: update an installed v2 or v2.1 app to v2.2, keeping your game.
#  - mouse fix (from v2.1)
#  - new menu scripts: Power settings (FPS caps, Low Power options)
# Safe to run more than once. Makes backups first.

HERE="$(cd "$(dirname "$0")" && pwd)"
FILES="$HERE/v2.2 files"
echo "World of Warplanes for Mac: update to v2.2"
echo

APP="${WOWP_APP:-/Applications/WorldOfWarplanes.app}"
if [ ! -d "$APP" ]; then
  echo "Couldn't find $APP"
  echo "Drag WorldOfWarplanes.app onto this window and press Return:"
  read -r APP
  APP="$(echo "$APP" | sed "s/^'//; s/'\$//; s/ *\$//; s/\\\\ / /g")"
fi
REG="$APP/Contents/SharedSupport/prefix/user.reg"
if [ ! -f "$REG" ]; then
  echo "That doesn't look like the World of Warplanes app (no settings file found)."
  echo "Nothing was changed."; exit 1
fi

if pgrep -f "$APP/Contents/SharedSupport" >/dev/null 2>&1; then
  echo "The game is still running. Quit it (and Game Center), then run this again."
  echo "Nothing was changed."; exit 1
fi

for f in prelaunch.sh lowpower.py power-settings-default.txt; do
  [ -f "$FILES/$f" ] || { echo "Missing \"v2.2 files/$f\". Keep the whole folder from the zip together."; echo "Nothing was changed."; exit 1; }
done

# 1) new menu scripts
ATH="$APP/Contents/Resources/Athena"
for f in prelaunch.sh lowpower.py; do [ -f "$ATH/$f" ] && [ ! -f "$ATH/$f.bak-before-v2.2" ] && cp "$ATH/$f" "$ATH/$f.bak-before-v2.2"; done
if ! cp "$FILES/prelaunch.sh" "$FILES/lowpower.py" "$FILES/power-settings-default.txt" "$ATH/"; then
  echo "macOS didn't allow the change."
  echo "Go to System Settings > Privacy & Security > App Management, turn on Terminal, then run this again."
  exit 1
fi
chmod 755 "$ATH/prelaunch.sh"
echo "Menu updated (Settings > Power settings)."

# 2) mouse fix
if grep -q '"MouseWarpOverride"="enable"' "$REG" && grep -q '"UseConfinementCursorClipping"="N"' "$REG"; then
  echo "Mouse fix: already installed."
  echo; echo "Done! You're on v2.2. Start the game as usual."; exit 0
fi

BACKUP="$REG.bak-before-mousefix"
[ -f "$BACKUP" ] || cp "$REG" "$BACKUP" || { echo "Couldn't make a backup. Nothing was changed."; exit 1; }

TMP="$REG.tmp-mousefix"
awk '
  { sub(/\r$/, "") }
  /^\[/ { insec = ($0 ~ /^\[Software\\\\Wine\\\\Mac Driver\]/) ; if ($0 ~ /^\[Software\\\\Wine\\\\Mac Driver\]/) seenmac=1 }
  /"UseConfinementCursorClipping"=/ { print "\"UseConfinementCursorClipping\"=\"N\""; donemac=1; next }
  /^\[Software\\\\Wine\\\\DirectInput\]/ { seendi=1 }
  /"MouseWarpOverride"=/ { print "\"MouseWarpOverride\"=\"enable\""; donedi=1; next }
  { print }
  insec && /^#time=/ && !donemac { print "\"UseConfinementCursorClipping\"=\"N\""; donemac=1 }
  END {
    if (!seenmac) { print ""; print "[Software\\\\Wine\\\\Mac Driver] 1764400000"; print "#time=1dc60feb5a94000"; print "\"UseConfinementCursorClipping\"=\"N\"" }
    if (!donedi) {
      if (seendi) { exit 3 }
      print ""; print "[Software\\\\Wine\\\\DirectInput] 1764400000"; print "#time=1dc60feb5a94000"; print "\"MouseWarpOverride\"=\"enable\""
    }
  }
' "$REG" > "$TMP"
rc=$?
if [ $rc -ne 0 ] || ! grep -q '"MouseWarpOverride"="enable"' "$TMP" || ! grep -q '"UseConfinementCursorClipping"="N"' "$TMP"; then
  rm -f "$TMP"
  echo "Something went wrong, so nothing was changed. Please report this on GitHub."; exit 1
fi

if ! mv "$TMP" "$REG"; then
  rm -f "$TMP"
  echo "macOS didn't allow the change."
  echo "Go to System Settings > Privacy & Security > App Management, turn on Terminal, then run this again."
  exit 1
fi

echo "Mouse fix: installed."
echo; echo "Done! You're on v2.2. Start the game as usual."
