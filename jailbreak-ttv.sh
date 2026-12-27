#!/usr/bin/env bash
# Telinux — jailbreak-ttv.sh
# TUI launcher for the Telstra TV 2 (4700TL) jailbreak.

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ICON_FILE="${SCRIPT_DIR}/telinux-icon-ascii.txt"

# --- colours ---------------------------------------------------------------
if [ -t 1 ]; then
  RESET=$'\033[0m'; BOLD=$'\033[1m'; DIM=$'\033[2m'
  GOLD=$'\033[38;5;214m'; CYAN=$'\033[38;5;51m'; GREY=$'\033[38;5;245m'
  RED=$'\033[38;5;203m'; GREEN=$'\033[38;5;114m'
else
  RESET=''; BOLD=''; DIM=''; GOLD=''; CYAN=''; GREY=''; RED=''; GREEN=''
fi

# --- load icon (trim trailing whitespace only) -----------------------------
ICON=()
if [ -f "$ICON_FILE" ]; then
  while IFS= read -r line || [ -n "$line" ]; do
    line="${line%"${line##*[![:space:]]}"}"
    ICON+=("$line")
  done < "$ICON_FILE"
else
  ICON=("  [ telinux-icon-ascii.txt not found ]  ")
fi

ICON_W=0
for line in "${ICON[@]}"; do
  [ "${#line}" -gt "$ICON_W" ] && ICON_W=${#line}
done
ICON_H=${#ICON[@]}

term_size() {
  ROWS=$(tput lines 2>/dev/null || true)
  COLS=$(tput cols  2>/dev/null || true)
  [[ "$ROWS" =~ ^[0-9]+$ ]] || ROWS=${LINES:-24}
  [[ "$COLS" =~ ^[0-9]+$ ]] || COLS=${COLUMNS:-80}
}

hr() {
  local n=$1 ch=$2 out='' i
  for ((i=0; i<n; i++)); do out+="$ch"; done
  printf '%s' "$out"
}

draw_menu() {
  term_size
  local tagline="T E L I N U X  ·  Telstra TV 2 (4700TL) jailbreak"
  local opt1="[ 1 ]  Start Jailbreak"
  local quit="q  quit"
  local block_h=$(( ICON_H + 4 + 1 + 2 ))
  local top=$(( (ROWS - block_h) / 2 ))
  [ "$top" -lt 0 ] && top=0
  local bottom=$(( ROWS - top - block_h ))
  [ "$bottom" -lt 0 ] && bottom=0

  printf '\033[H\033[2J'
  local i
  for ((i=0; i<top; i++)); do printf '\n'; done

  # icon, horizontally centred
  local pad
  pad=$(( (COLS - ICON_W) / 2 ))
  [ "$pad" -lt 0 ] && pad=0
  for line in "${ICON[@]}"; do
    printf '%*s' "$pad" ''
    printf '%s%s%s\n' "$GOLD" "$line" "$RESET"
  done

  # tagline
  printf '\n'
  pad=$(( (COLS - ${#tagline}) / 2 ))
  [ "$pad" -lt 0 ] && pad=0
  printf '%*s%s%s%s\n' "$pad" '' "$CYAN$BOLD" "$tagline" "$RESET"
  printf '\n'

  # menu (one option)
  local menu_w=$(( ${#opt1} + 6 ))
  pad=$(( (COLS - menu_w) / 2 ))
  [ "$pad" -lt 0 ] && pad=0
  printf '%*s%s%s  %s%s%s\n' "$pad" '' "$GREEN$BOLD" "$opt1" "" "$GREY" "" "$RESET"
  printf '%*s%s%s%s\n' "$pad" '' "$DIM$GREY" "  $quit" "$RESET"
  printf '\n'

  # prompt at bottom
  local prompt="Select an option: "
  pad=$(( (COLS - ${#prompt}) / 2 ))
  [ "$pad" -lt 0 ] && pad=0
  printf '%*s%s%s%s' "$pad" '' "$BOLD" "$prompt" "$RESET"
}

start_jailbreak() {
  term_size
  printf '\033[H\033[2J'
  local top=$(( (ROWS - 8) / 2 ))
  [ "$top" -lt 0 ] && top=0
  local i
  for ((i=0; i<top; i++)); do printf '\n'; done
  printf '\n  %s%s[ * ]%s %sStarting the Telinux jailbreak...%s\n\n' '' "$GREEN$BOLD" "$RESET" "$BOLD" "$RESET"
  printf '  %sThis stage is not wired up yet — menu scaffold only.%s\n\n' "$DIM$GREY" "$RESET"
  printf '  %sPress any key to return to the menu.%s' "$GREY" "$RESET"
  IFS= read -rsn1 _ 2>/dev/null || read -rsn1 _ || true
}

trap 'printf "\033[0m\033[?25h\033[?1049l"; exit 0' INT TERM
printf '\033[?1049h\033[?25l'

while true; do
  draw_menu
  if ! IFS= read -rsn1 key; then
    printf '\n'
    break
  fi
  case "$key" in
    1) start_jailbreak ;;
    q|Q) break ;;
  esac
done

printf '\033[?25h\033[0m\033[?1049l'
