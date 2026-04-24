#!/usr/bin/env bash
# ==========================================================================
# smoke-test.sh — launch an interactive shell with the Pride Shell theme
# sourced, WITHOUT touching your real ~/.zshrc / ~/.bashrc / fish config.
#
# Usage:
#   ./scripts/smoke-test.sh [zsh|bash|fish] [--mode=dark|light]
#                           [--rainbow=on|off] [--input=purple|default]
#                           [--ble=PATH]
#
# Examples:
#   ./scripts/smoke-test.sh bash
#   ./scripts/smoke-test.sh fish --mode=light --input=default
#   ./scripts/smoke-test.sh bash --ble=~/.local/share/blesh/ble.sh
#
# Notes:
#   - Prefers Homebrew shells at /opt/homebrew/bin and /usr/local/bin when
#     present (macOS), so you get bash 5+ / fish 4+ instead of the ancient
#     system bash.
#   - The --ble=PATH flag enables full ble.sh integration for the bash test.
#     If omitted, the script auto-detects ~/.local/share/blesh/ble.sh.
#   - Type `exit` (or Ctrl-D) in the spawned shell to return to your own.
# ==========================================================================

set -euo pipefail

# --- Locate repo root (script lives in repo/scripts/) -----------------------
SCRIPT_DIR="$( cd -P "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"
REPO_DIR="$( cd -P "$SCRIPT_DIR/.." >/dev/null 2>&1 && pwd )"

# --- Defaults ---------------------------------------------------------------
TARGET_SHELL=""
MODE="dark"
RAINBOW="on"
INPUT="purple"
BLE_PATH=""

# --- Arg parsing ------------------------------------------------------------
for arg in "$@"; do
    case "$arg" in
        zsh|bash|fish) TARGET_SHELL="$arg" ;;
        --mode=*)      MODE="${arg#--mode=}" ;;
        --rainbow=*)   RAINBOW="${arg#--rainbow=}" ;;
        --input=*)     INPUT="${arg#--input=}" ;;
        --ble=*)       BLE_PATH="${arg#--ble=}" ;;
        -h|--help)
            sed -n '2,22p' "$0" | sed 's/^# \{0,1\}//'
            exit 0
            ;;
        *)
            echo "smoke-test.sh: unknown arg: $arg" >&2
            echo "run with --help for usage" >&2
            exit 2
            ;;
    esac
done

if [ -z "$TARGET_SHELL" ]; then
    echo "smoke-test.sh: please specify a shell: zsh | bash | fish" >&2
    echo "  e.g. $0 bash" >&2
    exit 2
fi

# --- Helper: prefer Homebrew shell, fall back to PATH, else /bin ------------
_pick() {
    local name="$1"
    for p in "/opt/homebrew/bin/$name" "/usr/local/bin/$name"; do
        [ -x "$p" ] && { echo "$p"; return 0; }
    done
    command -v "$name" 2>/dev/null || echo "/bin/$name"
}

# --- Auto-detect ble.sh for bash -------------------------------------------
if [ "$TARGET_SHELL" = "bash" ] && [ -z "$BLE_PATH" ]; then
    _default_ble="$HOME/.local/share/blesh/ble.sh"
    [ -f "$_default_ble" ] && BLE_PATH="$_default_ble"
fi

# --- Run the target shell ---------------------------------------------------
case "$TARGET_SHELL" in
    zsh)
        ZSH_BIN="$(_pick zsh)"
        echo "[smoke-test] zsh       : $ZSH_BIN"
        echo "[smoke-test] theme     : $REPO_DIR/lesbiancolor.sh"
        echo "[smoke-test] mode=$MODE rainbow=$RAINBOW input=$INPUT"
        echo "[smoke-test] type 'exit' to leave"
        # -d -f: skip global/user zshrc so we test in isolation.
        PRIDE_THEME_MODE="$MODE" \
        RAINBOW_TYPING="$RAINBOW" \
        PRIDE_INPUT_COLOR="$INPUT" \
        "$ZSH_BIN" -d -f -i -c "
            source '$REPO_DIR/lesbiancolor.sh'
            # drop into an interactive zsh that inherits PROMPT
            exec '$ZSH_BIN' -d -f -i -c 'source \"$REPO_DIR/lesbiancolor.sh\"; \"\$ZSH_ARGZERO\" -i' 2>/dev/null || exec '$ZSH_BIN' -i
        "
        ;;

    bash)
        BASH_BIN="$(_pick bash)"
        echo "[smoke-test] bash      : $BASH_BIN"
        echo "[smoke-test] theme     : $REPO_DIR/lesbiancolor.bash"
        if [ -n "$BLE_PATH" ] && [ -f "$BLE_PATH" ]; then
            echo "[smoke-test] ble.sh    : $BLE_PATH (rainbow token highlighting enabled)"
        else
            echo "[smoke-test] ble.sh    : not found (prompt-only mode)"
            echo "[smoke-test]             install: https://github.com/akinomyoga/ble.sh"
        fi
        echo "[smoke-test] mode=$MODE rainbow=$RAINBOW input=$INPUT"
        echo "[smoke-test] type 'exit' to leave"
        # --noprofile --norc: skip user init files. Then hand-source via --rcfile.
        _rc="$(mktemp)"
        {
            if [ -n "$BLE_PATH" ] && [ -f "$BLE_PATH" ]; then
                printf 'source %q\n' "$BLE_PATH"
            fi
            printf 'export PRIDE_THEME_MODE=%q\n' "$MODE"
            printf 'export RAINBOW_TYPING=%q\n'   "$RAINBOW"
            printf 'export PRIDE_INPUT_COLOR=%q\n' "$INPUT"
            printf 'source %q\n' "$REPO_DIR/lesbiancolor.bash"
        } > "$_rc"
        # shellcheck disable=SC2064
        trap "rm -f '$_rc'" EXIT
        "$BASH_BIN" --noprofile --rcfile "$_rc" -i
        ;;

    fish)
        FISH_BIN="$(_pick fish)"
        echo "[smoke-test] fish      : $FISH_BIN"
        echo "[smoke-test] theme     : $REPO_DIR/lesbiancolor.fish"
        echo "[smoke-test] mode=$MODE rainbow=$RAINBOW input=$INPUT"
        echo "[smoke-test] type 'exit' to leave"
        "$FISH_BIN" -i -C "
            set -gx PRIDE_THEME_MODE $MODE
            set -gx RAINBOW_TYPING $RAINBOW
            set -gx PRIDE_INPUT_COLOR $INPUT
            source '$REPO_DIR/lesbiancolor.fish'
        "
        ;;
esac
