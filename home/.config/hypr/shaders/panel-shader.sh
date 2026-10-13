#!/usr/bin/env bash
# panel-shader.sh: switch the "punch" screen shader on and off.
# Usage: panel-shader.sh [toggle|on|off|reload]   (no argument = toggle)
#   reload: use after editing the knobs in punch.frag

SHADER="$HOME/.config/hypr/shaders/punch.frag"

set_shader() {
    hyprctl eval "hl.config({ decoration = { screen_shader = \"$1\" } })" >/dev/null
}

is_on() {
    hyprctl getoption decoration:screen_shader | grep -q "punch.frag"
}

case "${1:-toggle}" in
    on)     set_shader "$SHADER" ;;
    off)    set_shader "" ;;
    reload) set_shader ""; set_shader "$SHADER" ;;
    toggle) if is_on; then set_shader ""; else set_shader "$SHADER"; fi ;;
    *)      echo "usage: $(basename "$0") [toggle|on|off|reload]" >&2; exit 1 ;;
esac
