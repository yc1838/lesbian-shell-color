# ==========================================
# Pride Shell Theme (Lesbian & Trans Flag Edition) — fish port
# Open Source Version v1.1
# ==========================================
#
# Fish counterpart of lesbiancolor.sh (zsh). Delivers:
#   - the colored prompt via `fish_prompt`
#   - a per-token rainbow-flavored syntax highlighting via `fish_color_*`
#
# Fish's line editor is compiled into the fish binary and does not expose a
# user hook for per-word runtime coloring (unlike zsh's ZLE or ble.sh's
# layers), so we cannot produce a true per-word rainbow-as-you-type here.
# The `fish_color_*` approach below is the best faithful approximation.

# ------------------------------------------
# 1. Configuration (honor pre-existing values)
# ------------------------------------------
set -q PRIDE_THEME_MODE; or set -gx PRIDE_THEME_MODE dark
set -q RAINBOW_TYPING; or set -gx RAINBOW_TYPING on
set -q PRIDE_INPUT_COLOR; or set -gx PRIDE_INPUT_COLOR purple
set -q PRIDE_THEME_USER; or set -gx PRIDE_THEME_USER (whoami)

# Translate zsh/bash defaults that a shared installer might have written.
if test "$PRIDE_THEME_USER" = "%n"; or test "$PRIDE_THEME_USER" = '\u'
    set -gx PRIDE_THEME_USER (whoami)
end

# ------------------------------------------
# 2. Palette
# ------------------------------------------
if test "$PRIDE_THEME_MODE" = light
    set -g _ps_arrow  C93B4E
    set -g _ps_user   D9772B
    set -g _ps_at     888888
    set -g _ps_dir    A0507B
    set -g _ps_dollar 8B5099
    set -g _ps_input  8E6A9E
    set -g _ps_r1 C93B4E; set -g _ps_r2 D9772B; set -g _ps_r3 B59914
    set -g _ps_r4 3A965E; set -g _ps_r5 3465A4; set -g _ps_r6 8B5099
    set -g _ps_t1 3D99C8; set -g _ps_t2 D47087; set -g _ps_t3 888888
else
    set -g _ps_arrow  D84B20
    set -g _ps_user   EF7627
    set -g _ps_at     FFFFFF
    set -g _ps_dir    D162A4
    set -g _ps_dollar A30262
    set -g _ps_input  C197D2
    set -g _ps_r1 FF8A8A; set -g _ps_r2 FFB37C; set -g _ps_r3 FFE599
    set -g _ps_r4 A2E4B8; set -g _ps_r5 9BC1FF; set -g _ps_r6 D0B0FF
    set -g _ps_t1 5BCEFA; set -g _ps_t2 F5A9B8; set -g _ps_t3 FFFFFF
end

if test "$PRIDE_INPUT_COLOR" = default
    if test "$PRIDE_THEME_MODE" = light
        set -g _ps_input 333333
    else
        set -g _ps_input FFFFFF
    end
end

# ------------------------------------------
# 3. Prompt
# ------------------------------------------
function fish_prompt
    set -l arrow  (set_color $_ps_arrow)
    set -l user_c (set_color $_ps_user)
    set -l at_c   (set_color $_ps_at)
    set -l dir_c  (set_color $_ps_dir)
    set -l dol_c  (set_color $_ps_dollar)
    set -l in_c   (set_color $_ps_input)
    printf '%s➜ %s%s%s@%s%s %s$ %s' \
        "$arrow" "$user_c" "$PRIDE_THEME_USER" \
        "$at_c"  "$dir_c"  (prompt_pwd) \
        "$dol_c" "$in_c"
end

# ------------------------------------------
# 4. Per-token rainbow-ish syntax coloring
# ------------------------------------------
function _ps_fish_color_apply
    if test "$RAINBOW_TYPING" = on
        set -g fish_color_command         $_ps_r1
        set -g fish_color_option          $_ps_r2
        set -g fish_color_param           $_ps_r3
        set -g fish_color_quote           $_ps_r4
        set -g fish_color_keyword         $_ps_r5
        set -g fish_color_redirection     $_ps_r6
        set -g fish_color_operator        $_ps_t1
        set -g fish_color_escape          $_ps_t2
        set -g fish_color_end             $_ps_t3
        set -g fish_color_autosuggestion  808080
        set -g fish_color_comment         808080
    else
        # Rainbow off: everything in input color.
        for face in fish_color_command fish_color_keyword fish_color_param \
                    fish_color_option fish_color_quote fish_color_redirection \
                    fish_color_operator fish_color_escape fish_color_end
            set -g $face $_ps_input
        end
        set -g fish_color_autosuggestion 808080
        set -g fish_color_comment        808080
    end
end
_ps_fish_color_apply

# ------------------------------------------
# 5. Runtime toggles
# ------------------------------------------
function rainbow-on
    set -gx RAINBOW_TYPING on
    _ps_fish_color_apply
end

function rainbow-off
    set -gx RAINBOW_TYPING off
    _ps_fish_color_apply
end
