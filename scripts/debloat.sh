#!/usr/bin/env bash
# Disable (or re-enable) every package in a debloat list, over adb.
#
#   scripts/debloat.sh config/debloat.txt
#   scripts/debloat.sh --dry-run config/debloat.txt
#   scripts/debloat.sh --restore config/debloat.txt
#
# Nothing is uninstalled: this is `pm disable-user --user 0`, and --restore reverses it.
# ADB=/path/to/adb overrides the adb on PATH.
set -euo pipefail

ADB="${ADB:-adb}"
MODE=disable
DRY=0
LIST=""

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY=1 ;;
    --restore) MODE=enable ;;
    -h|--help) sed -n '2,9p' "$0"; exit 0 ;;
    *) LIST="$arg" ;;
  esac
done

[ -n "$LIST" ] || { echo "usage: $0 [--dry-run|--restore] <debloat list>" >&2; exit 2; }
[ -f "$LIST" ] || { echo "no such list: $LIST" >&2; exit 2; }

# Strip a UTF-8 BOM and CRLF, drop comments and blanks, keep the package name only.
PKGS=$(LC_ALL=C awk 'NR==1{sub(/^\357\273\277/,"")} {sub(/\r$/,""); print}' "$LIST" \
  | sed -E 's/[[:space:]]*#.*$//' | grep -vE '^[[:space:]]*$' || true)

BAD=$(printf '%s\n' "$PKGS" | grep -vE '^[A-Za-z_][A-Za-z0-9_]*(\.[A-Za-z0-9_]+)+$' || true)
if [ -n "$BAD" ]; then
  echo "refusing to run: these lines are not package names:" >&2
  printf '  %s\n' $BAD >&2
  exit 2
fi

[ -n "$PKGS" ] || { echo "list is empty: $LIST" >&2; exit 2; }

echo "mode: $MODE   list: $LIST   packages: $(printf '%s\n' "$PKGS" | wc -l | tr -d ' ')"
if [ "$DRY" = 1 ]; then
  while IFS= read -r p; do
    [ -n "$p" ] && printf 'would %s: %s\n' "$MODE" "$p"
  done <<< "$PKGS"
  exit 0
fi

fail=0
for p in $PKGS; do
  if [ "$MODE" = disable ]; then
    out=$("$ADB" shell pm disable-user --user 0 "$p" 2>&1) || true
  else
    out=$("$ADB" shell pm enable --user 0 "$p" 2>&1) || true
  fi
  case "$out" in
    *"new state"*|*enabled*|*disabled*) printf '  ok   %s\n' "$p" ;;
    *) printf '  FAIL %s  %s\n' "$p" "$out"; fail=$((fail+1)) ;;
  esac
done

echo "done, $fail failure(s)"
[ "$fail" = 0 ]
