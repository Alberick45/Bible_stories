#!/bin/sh
# Regression gate for the Godot port. Run from the repo root.
#   tools/check.sh          fast: every script compiles, scenes load, JSON/index valid (seconds)
#   tools/check.sh --full   also plays all chapters to their endings (a few minutes)
GODOT="${GODOT:-godot_console}"
command -v "$GODOT" >/dev/null 2>&1 || GODOT=godot
set -e
"$GODOT" --headless --path godot -s res://tests/lint.gd 2>&1 | tee /tmp/check.out
grep -q " 0 problems" /tmp/check.out
if [ "$1" = "--full" ]; then
  "$GODOT" --headless --path godot -s res://tests/smoke.gd 2>&1 | tee /tmp/smoke.out
  if grep -E "SCRIPT ERROR|Parse Error|SMOKE FAIL|ending=false" /tmp/smoke.out; then echo "FULL CHECK FAILED"; exit 1; fi
  "$GODOT" --headless --path godot -s res://tests/playtime.gd 2>&1 | tee /tmp/playtime.out          # the time limits
  grep -q "playtime: 0 problems" /tmp/playtime.out
  "$GODOT" --headless --path godot -s res://tests/voicepacks.gd 2>&1 | tee /tmp/voicepacks.out          # downloaded voices
  grep -q "voicepacks: 0 problems" /tmp/voicepacks.out
  "$GODOT" --headless --path godot -s res://tests/games.gd 2>&1 | tee /tmp/games.out          # the games for every age
  if grep -E "SCRIPT ERROR|Parse Error|GAMES FAIL" /tmp/games.out; then echo "FULL CHECK FAILED"; exit 1; fi
fi
echo "check OK"
