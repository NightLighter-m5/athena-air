#!/bin/sh
# World of Warplanes for Mac: mouse fix for people who already have v2.
# Adds the two v2.1 mouse settings to your existing app, so you keep your downloaded game.
# Safe to run more than once. Makes a backup first.

echo "World of Warplanes for Mac: v2 mouse fix"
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

if grep -q '"MouseWarpOverride"="enable"' "$REG" && grep -q '"UseConfinementCursorClipping"="N"' "$REG"; then
  echo "The mouse fix is already installed. Nothing to do."; exit 0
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

echo "Done! The mouse fix is installed. Start the game as usual."
echo "(Backup of your old settings: user.reg.bak-before-mousefix inside the app.)"
