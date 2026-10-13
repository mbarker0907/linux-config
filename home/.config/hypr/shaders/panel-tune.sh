#!/usr/bin/env bash
# panel-tune.sh: a live "equalizer" for the punch.frag screen shader.
# Every change is written into punch.frag and applied to the screen at once.
#
#   j / k  or  Down / Up      choose a knob
#   l / h  or  Right / Left   turn it up / down
#   0                         reset this knob to neutral (no effect)
#   t                         toggle the shader off/on (compare before/after)
#   q                         quit (your values stay saved in punch.frag)

DIR="$(dirname "$(readlink -f "$0")")"   # folder this script lives in
SHADER="$DIR/punch.frag"
SWITCH="$DIR/panel-shader.sh"

KNOBS=(BLACK_POINT WHITE_POINT GAMMA CONTRAST SATURATION RED_GAIN GREEN_GAIN BLUE_GAIN)
STEPS=(0.02        0.02        0.05  0.25     0.10       0.02     0.02       0.02)
NEUTRAL=(0.00      1.00        1.00  1.00     1.00       1.00     1.00       1.00)

get() {   # read a knob's current value from the shader file
    sed -n "s/^const float $1 *= *\([0-9.]*\);.*/\1/p" "$SHADER"
}

set_value() {   # write a new value into the shader file
    sed -i "s/^\(const float $1 *= *\)[0-9.]*;/\1$2;/" "$SHADER"
}

add() {   # bash can't do decimals, so awk does the maths (never below 0)
    awk -v a="$1" -v b="$2" 'BEGIN { v = a + b; if (v < 0) v = 0; printf "%.2f", v }'
}

# Applying without flicker: switching the shader off and on (reload) shows one
# unshaded frame each time, which looks like flickering. Instead, copy the file
# to one of two "live" paths and point Hyprland at the other one each time.
# A new path makes Hyprland load the new version directly, with no "off" moment.
LIVE_DIR="${XDG_RUNTIME_DIR:-/tmp}"
slot=A
apply() {
    slot=$([ "$slot" = A ] && echo B || echo A)
    cp "$SHADER" "$LIVE_DIR/live-$slot-punch.frag"
    hyprctl eval "hl.config({ decoration = { screen_shader = \"$LIVE_DIR/live-$slot-punch.frag\" } })" >/dev/null
}

sel=0
"$SWITCH" on

while true; do
    clear
    echo "Panel equalizer  (j/k choose, h/l adjust, 0 reset, t compare, q quit)"
    echo
    for i in "${!KNOBS[@]}"; do
        marker="  "; [ "$i" -eq "$sel" ] && marker="> "
        printf "%s%-12s %6s\n" "$marker" "${KNOBS[$i]}" "$(get "${KNOBS[$i]}")"
    done

    read -rsn1 key
    if [ "$key" = $'\e' ]; then   # arrow keys arrive as Esc + [ + letter
        read -rsn2 rest
        case "$rest" in
            "[A") key=k ;; "[B") key=j ;; "[C") key=l ;; "[D") key=h ;;
        esac
    fi

    knob="${KNOBS[$sel]}"
    case "$key" in
        j) sel=$(( (sel + 1) % ${#KNOBS[@]} )) ;;
        k) sel=$(( (sel - 1 + ${#KNOBS[@]}) % ${#KNOBS[@]} )) ;;
        l) set_value "$knob" "$(add "$(get "$knob")" "${STEPS[$sel]}")"; apply ;;
        h) set_value "$knob" "$(add "$(get "$knob")" "-${STEPS[$sel]}")"; apply ;;
        0) set_value "$knob" "${NEUTRAL[$sel]}"; apply ;;
        t) "$SWITCH" toggle ;;
        q) "$SWITCH" on; clear; echo "Saved in $SHADER"; exit 0 ;;
    esac
done
