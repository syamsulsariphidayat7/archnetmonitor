#!/usr/bin/env bash
# Apply and persist fork-specific startup defaults.
#
# config.json (Settings -> Custom) is the UI source of truth; this script writes
# the chosen value into the user's Hyprland custom startup files as well, so the
# value is applied by Hyprland itself on the next boot - before (and without)
# Quickshell running.
#
# Usage: boot-defaults.sh <target> <value>
#   pointer-size <px>    live-applies `hyprctl setcursor <theme> <px>` and writes
#                        cursorSize into ~/.config/hypr/custom/env.lua (that file
#                        exports XCURSOR_SIZE/HYPRCURSOR_SIZE for the next boot,
#                        and the user's custom/execs.lua already calls
#                        `hyprctl setcursor` with the same variable).
#   volume <percent>     live-applies the default-sink volume and keeps a small
#                        managed block in ~/.config/hypr/custom/execs.lua.

set -u

target="${1:-}"
value="${2:-}"
custom_dir="${HOME}/.config/hypr/custom"
execs_file="${custom_dir}/execs.lua"
env_file="${custom_dir}/env.lua"

block_begin="-- BEGIN bariska-boot-defaults: volume"
block_end="-- END bariska-boot-defaults: volume"

die() {
    echo "boot-defaults: $*" >&2
    exit 2
}

[ -n "$target" ] && [ -n "$value" ] || die "usage: boot-defaults.sh <pointer-size|volume> <value>"

case "$target" in
    pointer-size | volume)
        [[ "$value" =~ ^[0-9]+$ ]] || die "$target expects an integer, got '$value'"
        ;;
    *)
        die "unknown target '$target'"
        ;;
esac

cursor_theme() {
    local theme="Bibata-Modern-Classic" found=""
    if [ -f "$env_file" ]; then
        found="$(sed -nE 's/^[[:space:]]*cursorTheme[[:space:]]*=[[:space:]]*"([^"]+)".*/\1/p' "$env_file" | head -n1)"
        [ -n "$found" ] && theme="$found"
    fi
    printf '%s' "$theme"
}

# Quickshell's earbang protection reverts a single jump larger than
# audio.protection.maxAllowedIncrease (10% by default). Walk to the target in 5%
# steps so an external set-volume is never treated as a bang.
ramp_volume() {
    local want="$1" cur v
    command -v wpctl >/dev/null 2>&1 || return 0

    cur="$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null | awk '{printf "%d", $2*100}')"
    [ -n "$cur" ] || cur="$want"

    v=$((cur + 5))
    while [ "$v" -lt "$want" ]; do
        wpctl set-volume @DEFAULT_AUDIO_SINK@ "${v}%" >/dev/null 2>&1 || true
        sleep 0.03
        v=$((v + 5))
    done
    wpctl set-volume @DEFAULT_AUDIO_SINK@ "${want}%" >/dev/null 2>&1 || true
}

# Drop a previously managed block (markers included) so re-runs stay idempotent.
strip_block() {
    local file="$1"
    local begin="$2"
    local end="$3"
    local tmp="${file}.tmp.$$"
    [ -f "$file" ] || return 0
    awk -v b="$begin" -v e="$end" '
        $0 == b { skip = 1; next }
        $0 == e { skip = 0; next }
        skip != 1 { print }
    ' "$file" > "$tmp" && mv "$tmp" "$file"
}

case "$target" in
    pointer-size)
        mkdir -p "$custom_dir"
        [ -f "$env_file" ] || : > "$env_file"

        # env.lua is the single source of truth for the pointer size.
        if grep -qE '^[[:space:]]*cursorSize[[:space:]]*=' "$env_file"; then
            sed -i -E "s/^([[:space:]]*cursorSize[[:space:]]*=[[:space:]]*)[0-9]+/\1${value}/" "$env_file"
        else
            printf '\ncursorSize = %s\n' "$value" >> "$env_file"
        fi

        if command -v hyprctl >/dev/null 2>&1; then
            hyprctl setcursor "$(cursor_theme)" "$value" >/dev/null 2>&1 || true
        fi
        ;;
    volume)
        mkdir -p "$custom_dir"
        [ -f "$execs_file" ] || : > "$execs_file"

        strip_block "$execs_file" "$block_begin" "$block_end"
        block="$(cat <<'LUA'
-- BEGIN bariska-boot-defaults: volume
hl.on("hyprland.start", function ()
    -- Volume awal saat boot (diatur dari Settings -> Custom)
    hl.exec_cmd([==[sleep 1 && target=VOLUME_PLACEHOLDER; cur=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null | awk '{printf "%d", $2*100}'); [ -n "$cur" ] || cur=$target; v=$((cur+5)); while [ "$v" -lt "$target" ]; do wpctl set-volume @DEFAULT_AUDIO_SINK@ "${v}%"; sleep 0.03; v=$((v+5)); done; wpctl set-volume @DEFAULT_AUDIO_SINK@ "${target}%"]==])
end)
-- END bariska-boot-defaults: volume
LUA
)"
        block="${block//VOLUME_PLACEHOLDER/$value}"
        printf '\n%s\n' "$block" >> "$execs_file"

        ramp_volume "$value"
        ;;
esac

echo "boot-defaults: ${target}=${value}"
