#!/usr/bin/env bash
# Telinux — jailbreak-ttv.sh
# TUI launcher for the Telstra TV 2 (4700TL) jailbreak.

set -u
export LC_ALL=en_US.UTF-8

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ICON_FILE="${SCRIPT_DIR}/telinux-icon-ascii.txt"

# --- colours ---------------------------------------------------------------
if [ -t 1 ]; then
  RESET=$'\033[0m'; BOLD=$'\033[1m'; DIM=$'\033[2m'
  GOLD=$'\033[1;38;5;220m'; CYAN=$'\033[38;5;51m'; GREY=$'\033[38;5;245m'
  GREEN=$'\033[38;5;114m'
else
  RESET=''; BOLD=''; DIM=''; GOLD=''; CYAN=''; GREY=''; GREEN=''
fi

term_size() {
  ROWS=$(tput lines 2>/dev/null || true)
  COLS=$(tput cols  2>/dev/null || true)
  [[ "$ROWS" =~ ^[0-9]+$ ]] || ROWS=${LINES:-24}
  [[ "$COLS" =~ ^[0-9]+$ ]] || COLS=${COLUMNS:-80}
}

# --- build the icon for the current terminal size --------------------------
# If the terminal is large enough, use telinux-icon-ascii.txt as-is.
# Otherwise rasterise + downscale it and render with half-block glyphs.
build_icon() {
  term_size
  local avail_w=$(( COLS - 2 ))
  local avail_h=$(( ROWS - 8 ))
  [ "$avail_h" -lt 6 ] && avail_h=6
  [ "$avail_w" -lt 20 ] && avail_w=20

  ICON=()
  local line
  while IFS= read -r line; do
    ICON+=("$line")
  done < <(awk -v avail_w="$avail_w" -v avail_h="$avail_h" '
    function dens(c) {
      if (c == " ") return 0;
      if (index(".,'"'"':;~-_`\"", c) > 0) return 1;
      if (index("=+<>", c) > 0) return 1.8;
      if (c ~ /[0-9A-Z]/) return 3.4;
      if (index("$@#%&8Q0O", c) > 0) return 4.5;
      return 2.6;
    }
    {
      line = $0;
      sub(/[ \t\r]+$/, "", line);
      a[NR] = line;
      if (length(line) > W) W = length(line);
    }
    END {
      H = NR;
      if (H == 0) { print "[ icon missing ]"; exit; }
      s = 1;
      if (W > avail_w) s = avail_w / W;
      if (H * s > avail_h) s = avail_h / H;
      if (s >= 1) { for (y = 1; y <= H; y++) print a[y]; exit; }
      th = int(H * s);
      tw = int(W * s * 1.6);
      if (tw > avail_w) tw = avail_w;
      if (tw < 6) tw = 6;
      if (th < 4) th = 4;
      ph = th * 2;
      for (py = 0; py < ph; py++) {
        y0 = py * H / ph; y1 = (py + 1) * H / ph;
        for (tx = 0; tx < tw; tx++) {
          x0 = tx * W / tw; x1 = (tx + 1) * W / tw;
          tot = 0; cnt = 0;
          for (yy = int(y0) + 1; yy <= int(y1 + 0.999999) && yy <= H; yy++)
            for (xx = int(x0) + 1; xx <= int(x1 + 0.999999) && xx <= W; xx++) {
              tot += dens(substr(a[yy], xx, 1)); cnt++;
            }
          px[py, tx] = (cnt && tot / cnt > 0.9) ? 1 : 0;
        }
      }
      for (ty = 0; ty < th; ty++) {
        row = "";
        for (tx = 0; tx < tw; tx++) {
          top = px[ty * 2, tx]; bot = px[ty * 2 + 1, tx];
          if (top && bot) row = row "█";
          else if (top) row = row "▀";
          else if (bot) row = row "▄";
          else row = row " ";
        }
        print row;
      }
    }' "$ICON_FILE")

  ICON_W=0
  for line in "${ICON[@]}"; do
    [ "${#line}" -gt "$ICON_W" ] && ICON_W=${#line}
  done
  ICON_H=${#ICON[@]}
}

draw_menu() {
  build_icon
  local tagline="T E L I N U X  ·  Telstra TV 2 (4700TL) jailbreak"
  local opt1="[ 1 ]  Start Jailbreak"
  local quit="q  quit"
  local block_h=$(( ICON_H + 7 ))
  local top=$(( (ROWS - block_h) / 2 ))
  [ "$top" -lt 0 ] && top=0
  local pad i

  printf '\033[H\033[2J'
  for ((i = 0; i < top; i++)); do printf '\n'; done

  # icon, horizontally centred as a block (keep original relative spacing)
  pad=$(( (COLS - ICON_W) / 2 ))
  [ "$pad" -lt 0 ] && pad=0
  for line in "${ICON[@]}"; do
    printf '%*s%s%s%s\n' "$pad" '' "$GOLD" "$line" "$RESET"
  done

  # tagline
  printf '\n'
  pad=$(( (COLS - ${#tagline}) / 2 ))
  [ "$pad" -lt 0 ] && pad=0
  printf '%*s%s%s%s\n' "$pad" '' "$CYAN$BOLD" "$tagline" "$RESET"
  printf '\n'

  # menu (one option), each line centred
  pad=$(( (COLS - ${#opt1}) / 2 ))
  [ "$pad" -lt 0 ] && pad=0
  printf '%*s%s%s%s\n' "$pad" '' "$GREEN$BOLD" "$opt1" "$RESET"
  pad=$(( (COLS - ${#quit}) / 2 ))
  [ "$pad" -lt 0 ] && pad=0
  printf '%*s%s%s%s\n' "$pad" '' "$DIM$GREY" "$quit" "$RESET"
  printf '\n'

  # prompt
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
  for ((i = 0; i < top; i++)); do printf '\n'; done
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
