# -*- bash -*-
# ==========================================
# Pride Shell Theme (Lesbian & Trans Flag Edition) — bash port
# Open Source Version v1.1
# ==========================================
#
# This file is the bash counterpart of lesbiancolor.sh (zsh).
# It delivers:
#   - the colored prompt (always, via PS1)
#   - a rainbow-ish syntax highlight IF ble.sh (https://github.com/akinomyoga/ble.sh)
#     is loaded before this file is sourced. Without ble.sh, only the prompt
#     is colored — bash's plain Readline has no line-pre-redraw hook, so true
#     per-word rainbow-as-you-type is not possible without ble.sh.
#
# Safety: refuse to run under non-bash shells.
if [ -z "${BASH_VERSION:-}" ]; then
    return 0 2>/dev/null || exit 0
fi

# ------------------------------------------
# 1. Configuration
# ------------------------------------------
: "${PRIDE_THEME_MODE:=dark}"     # "dark" | "light"
: "${PRIDE_THEME_USER:=\\u}"       # bash prompt escape for real username
: "${RAINBOW_TYPING:=on}"          # "on" | "off"
: "${PRIDE_INPUT_COLOR:=purple}"   # "purple" | "default"

# Translate zsh-style defaults that a shared installer might have written.
if [ "$PRIDE_THEME_USER" = "%n" ]; then
    PRIDE_THEME_USER='\u'
fi

# ------------------------------------------
# 2. Palette
# ------------------------------------------
if [ "$PRIDE_THEME_MODE" = "light" ]; then
    _ps_arrow="C93B4E"; _ps_user="D9772B"; _ps_at="888888"
    _ps_dir="A0507B";   _ps_dollar="8B5099"; _ps_input="8E6A9E"
    _ps_r1="C93B4E"; _ps_r2="D9772B"; _ps_r3="B59914"
    _ps_r4="3A965E"; _ps_r5="3465A4"; _ps_r6="8B5099"
    _ps_t1="3D99C8"; _ps_t2="D47087"; _ps_t3="888888"
else
    _ps_arrow="D84B20"; _ps_user="EF7627"; _ps_at="FFFFFF"
    _ps_dir="D162A4";   _ps_dollar="A30262"; _ps_input="C197D2"
    _ps_r1="FF8A8A"; _ps_r2="FFB37C"; _ps_r3="FFE599"
    _ps_r4="A2E4B8"; _ps_r5="9BC1FF"; _ps_r6="D0B0FF"
    _ps_t1="5BCEFA"; _ps_t2="F5A9B8"; _ps_t3="FFFFFF"
fi

if [ "$PRIDE_INPUT_COLOR" = "default" ]; then
    if [ "$PRIDE_THEME_MODE" = "light" ]; then
        _ps_input="333333"
    else
        _ps_input="FFFFFF"
    fi
fi

# ------------------------------------------
# 3. Helpers — hex -> 24-bit ANSI
# ------------------------------------------
# Wrapped variant (for PS1): uses \[ \] so Readline knows these bytes are
# non-printing and doesn't miscalculate the cursor column.
_ps_fg_ps1() {
    local h="$1"
    printf '\\[\033[38;2;%d;%d;%dm\\]' \
        "$((16#${h:0:2}))" "$((16#${h:2:2}))" "$((16#${h:4:2}))"
}

# ------------------------------------------
# 4. Prompt
# ------------------------------------------
_ps_reset_ps1='\[\033[0m\]'

PS1="$(_ps_fg_ps1 "$_ps_arrow")➜ $(_ps_fg_ps1 "$_ps_user")${PRIDE_THEME_USER}$(_ps_fg_ps1 "$_ps_at")@$(_ps_fg_ps1 "$_ps_dir")\W $(_ps_fg_ps1 "$_ps_dollar")\$ $(_ps_fg_ps1 "$_ps_input")"

# PS0 is emitted right after the user hits Enter, before the command runs.
# We use it to reset colors so the command's own output isn't tinted.
PS0='\[\033[0m\]'

# ------------------------------------------
# 5. Optional ble.sh integration — per-token rainbow coloring
# ------------------------------------------
# ble.sh exposes a `ble-face` helper to recolor syntax highlight faces.
# We map different token categories to different flag colors. This is not
# a true per-word rainbow (bash's Readline cannot do that), but with ble.sh
# loaded it produces a multi-color, rainbow-flavored typing experience.
_ps_ble_apply() {
    [ -z "${BLE_VERSION:-}" ] && return 0
    if ! command -v ble-face >/dev/null 2>&1; then
        return 0
    fi
    if [ "$RAINBOW_TYPING" = "on" ]; then
        ble-face -s command_builtin      "fg=#${_ps_r1}" 2>/dev/null || true
        ble-face -s command_function     "fg=#${_ps_r2}" 2>/dev/null || true
        ble-face -s command_alias        "fg=#${_ps_r3}" 2>/dev/null || true
        ble-face -s command_file         "fg=#${_ps_r4}" 2>/dev/null || true
        ble-face -s command_keyword      "fg=#${_ps_r5}" 2>/dev/null || true
        ble-face -s command_suffix       "fg=#${_ps_r6}" 2>/dev/null || true
        ble-face -s syntax_default       "fg=#${_ps_input}" 2>/dev/null || true
        ble-face -s syntax_quoted        "fg=#${_ps_t1}" 2>/dev/null || true
        ble-face -s syntax_expr          "fg=#${_ps_t2}" 2>/dev/null || true
        ble-face -s syntax_varname       "fg=#${_ps_r2}" 2>/dev/null || true
        ble-face -s syntax_param_expansion "fg=#${_ps_r6}" 2>/dev/null || true
        ble-face -s argument_option      "fg=#${_ps_t1}" 2>/dev/null || true
    else
        # Rainbow off: everything in the single input color.
        local f
        for f in command_builtin command_function command_alias command_file \
                 command_keyword command_suffix syntax_default syntax_quoted \
                 syntax_expr syntax_varname syntax_param_expansion argument_option; do
            ble-face -s "$f" "fg=#${_ps_input}" 2>/dev/null || true
        done
    fi
}
_ps_ble_apply

# ------------------------------------------
# 6. Runtime toggles
# ------------------------------------------
rainbow-on() {
    export RAINBOW_TYPING="on"
    _ps_ble_apply
}
rainbow-off() {
    export RAINBOW_TYPING="off"
    _ps_ble_apply
}
