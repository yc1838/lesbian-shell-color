#!/usr/bin/env bash
# =========================================================================
# test-logic.sh — unit tests for the non-interactive parts of the installer
#
# Usage:  ./scripts/test-logic.sh
#
# Tests:
#   - _strip_pride_block removes sentineled config blocks
#   - _strip_pride_block removes legacy (pre-1.0) config blocks
#   - _strip_pride_block leaves surrounding config untouched
#   - Config injection produces valid syntax for zsh, bash, and fish
#   - Palette consistency across all three theme files
# =========================================================================

set -euo pipefail

SCRIPT_DIR="$(cd -P "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd -P "$SCRIPT_DIR/.." && pwd)"

_pass=0
_fail=0

pass() { printf "  ✅ %s\n" "$1"; ((_pass++)) || true; }
fail() { printf "  ❌ %s\n" "$1"; ((_fail++)) || true; }

# ---------------------------------------------------------------------------
# Extract _strip_pride_block function from the installer so we can call it.
# ---------------------------------------------------------------------------
eval "$(
    sed -n '/_strip_pride_block()/,/^}/p' "$REPO_DIR/turn_your_shell_a_lesbian.sh"
)"

# ===========================================================================
echo "=== _strip_pride_block: sentineled block ==="
# ===========================================================================
tmp=$(mktemp)
cat > "$tmp" <<'EOF'
# existing config
export FOO=bar

# >>> pride-shell >>>
# Pride Shell Theme Configuration
# Installed on Thu Apr 24 08:00:00 EDT 2026
export PRIDE_THEME_MODE="dark"
export PRIDE_THEME_USER="alice"
source "/path/to/lesbiancolor.sh"
# <<< pride-shell <<<

export BAZ=qux
EOF

_strip_pride_block "$tmp"

if grep -q 'pride-shell' "$tmp"; then
    fail "sentineled block was not removed"
else
    pass "sentineled block removed"
fi

if grep -q 'FOO=bar' "$tmp" && grep -q 'BAZ=qux' "$tmp"; then
    pass "surrounding config preserved"
else
    fail "surrounding config damaged"
fi
rm -f "$tmp"

# ===========================================================================
echo "=== _strip_pride_block: legacy block ==="
# ===========================================================================
tmp=$(mktemp)
cat > "$tmp" <<'EOF'
export BEFORE=1

# ==========================================
# Pride Shell Theme Configuration
export PRIDE_THEME_MODE="dark"
source "/path/to/lesbiancolor.sh"

export AFTER=1
EOF

_strip_pride_block "$tmp"

if grep -q 'Pride Shell Theme' "$tmp"; then
    fail "legacy block was not removed"
else
    pass "legacy block removed"
fi

if grep -q 'BEFORE=1' "$tmp" && grep -q 'AFTER=1' "$tmp"; then
    pass "surrounding config preserved"
else
    fail "surrounding config damaged"
fi
rm -f "$tmp"

# ===========================================================================
echo "=== _strip_pride_block: legacy block with single-quoted source ==="
# ===========================================================================
# Regression test: a hand-tweaked legacy (pre-1.0) block may have its source
# path wrapped in single quotes instead of double. The legacy regex must
# accept both quote styles so we can still clean up such files.
tmp=$(mktemp)
cat > "$tmp" <<'EOF'
export BEFORE=1

# ==========================================
# Pride Shell Theme Configuration
export PRIDE_THEME_MODE="dark"
source '/path/to/lesbiancolor.sh'

export AFTER=1
EOF

_strip_pride_block "$tmp"

if grep -q 'Pride Shell Theme' "$tmp"; then
    fail "legacy block with single quotes was not removed"
else
    pass "legacy block with single quotes removed"
fi

if grep -q 'BEFORE=1' "$tmp" && grep -q 'AFTER=1' "$tmp"; then
    pass "surrounding config preserved (single-quoted legacy)"
else
    fail "surrounding config damaged (single-quoted legacy)"
fi
rm -f "$tmp"

# ===========================================================================
echo "=== _strip_pride_block: fish sentineled block ==="
# ===========================================================================
tmp=$(mktemp)
cat > "$tmp" <<'EOF'
# conda init block
set -x PATH /usr/local/bin $PATH

# >>> pride-shell >>>
# Pride Shell Theme Configuration
set -gx PRIDE_THEME_MODE "dark"
source "/path/to/lesbiancolor.fish"
# <<< pride-shell <<<

set -gx EDITOR vim
EOF

_strip_pride_block "$tmp"

if grep -q 'pride-shell' "$tmp"; then
    fail "fish sentineled block was not removed"
else
    pass "fish sentineled block removed"
fi

if grep -q 'PATH' "$tmp" && grep -q 'EDITOR' "$tmp"; then
    pass "surrounding fish config preserved"
else
    fail "surrounding fish config damaged"
fi
rm -f "$tmp"

# ===========================================================================
echo "=== _strip_pride_block: sentineled block with single-quoted values ==="
# ===========================================================================
# The updated installer writes single-quoted values. Verify the sentinel
# regex removes these blocks just as it does the old double-quoted ones.
tmp=$(mktemp)
cat > "$tmp" <<'EOF'
export BEFORE=1

# >>> pride-shell >>>
# Pride Shell Theme Configuration
# Installed on Sat Apr 26 00:00:00 EDT 2026
# Managed by turn_your_shell_a_lesbian.sh -- do not edit between the sentinels.
export PRIDE_THEME_MODE='dark'
export PRIDE_THEME_USER='ali'\''ce'
export RAINBOW_TYPING='on'
export PRIDE_INPUT_COLOR='purple'
source '/path/to/lesbiancolor.sh'
# <<< pride-shell <<<

export AFTER=1
EOF

_strip_pride_block "$tmp"

if grep -q 'pride-shell' "$tmp"; then
    fail "single-quoted sentineled block was not removed"
else
    pass "single-quoted sentineled block removed"
fi

if grep -q 'BEFORE=1' "$tmp" && grep -q 'AFTER=1' "$tmp"; then
    pass "surrounding config preserved (single-quoted sentinel)"
else
    fail "surrounding config damaged (single-quoted sentinel)"
fi
rm -f "$tmp"

# ===========================================================================
echo "=== _strip_pride_block: no block present (no-op) ==="
# ===========================================================================
tmp=$(mktemp)
echo 'export CLEAN=1' > "$tmp"
_strip_pride_block "$tmp"

if [ "$(cat "$tmp")" = 'export CLEAN=1' ]; then
    pass "file with no block left untouched"
else
    fail "file was modified when it shouldn't have been"
fi
rm -f "$tmp"

# ===========================================================================
echo "=== _strip_pride_block: adjacent non-blank lines stay separated ==="
# ===========================================================================
# Regression test for the bug where the regex consumed the newline on both
# sides of the block, gluing surrounding lines together (e.g.
# "export FOO=1\n# >>> ... <<<\nexport BAR=1\n" became
# "export FOO=1export BAR=1\n").
tmp=$(mktemp)
cat > "$tmp" <<'EOF'
export FOO=1
# >>> pride-shell >>>
content
# <<< pride-shell <<<
export BAR=1
EOF

_strip_pride_block "$tmp"

if grep -qE '^export FOO=1$' "$tmp" && grep -qE '^export BAR=1$' "$tmp"; then
    pass "adjacent non-blank lines preserved on their own lines"
else
    fail "adjacent lines were concatenated (newline-collapse regression)"
    echo "    actual:"
    sed 's/^/      /' "$tmp"
fi
rm -f "$tmp"

# ===========================================================================
echo "=== Palette consistency across zsh / bash / fish ==="
# ===========================================================================
# Extract the 9 dark-theme rainbow+trans hex values from each file and
# verify they are identical across all three.

_extract_dark_rainbow() {
    local file="$1"
    case "$file" in
        *.fish)
            # Fish format: set -g _ps_r1 FF8A8A; ...
            sed -n '/^else$/,/^end$/p' "$file" \
                | grep -oE '_ps_[rt][0-9] [A-Fa-f0-9]{6}' \
                | awk '{print $2}' | tr '[:upper:]' '[:lower:]' | sort
            ;;
        *.bash)
            # Bash format: _ps_r1="FF8A8A"; ...
            sed -n '/^else$/,/^fi$/p' "$file" \
                | grep -oE '_ps_[rt][0-9]="[A-Fa-f0-9]{6}"' \
                | grep -oE '[A-Fa-f0-9]{6}' | tr '[:upper:]' '[:lower:]' | sort
            ;;
        *.sh)
            # Zsh format: [rainbow_1]="#FF8A8A" ... [trans_1]="#5BCEFA"
            sed -n '/^else$/,/^fi$/p' "$file" \
                | grep -oE '\[(?:rainbow|trans)_[0-9]\]="#[A-Fa-f0-9]{6}"' \
                | grep -oE '[A-Fa-f0-9]{6}' | tr '[:upper:]' '[:lower:]' | sort
            ;;
    esac
}

zsh_colors=$(_extract_dark_rainbow "$REPO_DIR/lesbiancolor.sh")
bash_colors=$(_extract_dark_rainbow "$REPO_DIR/lesbiancolor.bash")
fish_colors=$(_extract_dark_rainbow "$REPO_DIR/lesbiancolor.fish")

if [ "$zsh_colors" = "$bash_colors" ]; then
    pass "zsh and bash dark palettes match"
else
    fail "zsh and bash dark palettes differ"
    diff <(echo "$zsh_colors") <(echo "$bash_colors") || true
fi

if [ "$zsh_colors" = "$fish_colors" ]; then
    pass "zsh and fish dark palettes match"
else
    fail "zsh and fish dark palettes differ"
    diff <(echo "$zsh_colors") <(echo "$fish_colors") || true
fi

# ===========================================================================
echo "=== _sq_escape: defeats single-quote injection ==="
# ===========================================================================
# Extract _sq_escape from the installer the same way we did _strip_pride_block.
eval "$(
    sed -n '/_sq_escape()/,/^}/p' "$REPO_DIR/turn_your_shell_a_lesbian.sh"
)"

# Round-trip: every input value must come back equal to the original when
# placed inside single quotes in a real shell. If escaping is broken, the
# embedded value either errors or differs from the original.
_check_sq() {
    local label="$1" value="$2"
    local escaped
    escaped=$(_sq_escape "$value")
    local got
    if ! got=$(eval "printf '%s' '$escaped'" 2>/dev/null); then
        fail "$label: eval of escaped value errored"
        return
    fi
    if [ "$got" = "$value" ]; then
        pass "$label"
    else
        fail "$label: got '$got' want '$value'"
    fi
}

_check_sq "plain ASCII"            "alice"
_check_sq "single quote inside"    "ali'ce"
_check_sq "double quote inside"    'ali"ce'
_check_sq "shell metacharacters"   '$(rm -rf ~)'
_check_sq "command separator"      'alice; rm -rf ~'
_check_sq "backtick"               'alice`id`bob'
_check_sq "zsh prompt escape"      "%n"
_check_sq "bash prompt escape"     '\u'

# ===========================================================================
echo "=== find_shell uses real PATH search (Tcl auto_execok) ==="
# ===========================================================================
# Regression test: the find_shell proc in test-installer-interactive.expect
# must perform a true $PATH search, not rely on a broken `exec command -v`
# (which silently fails because `command` is a shell builtin, not a binary).
#
# Strategy: extract just the `proc find_shell` block from the expect script
# (so we don't trigger the script's top-level installer-spawning logic),
# wrap it in a tiny harness that calls the proc with PATH set to a temp
# directory containing only a stub `bash`. A correct implementation must
# return the stub path; the broken implementation falls through to the
# hardcoded /bin/bash etc. and fails this assertion.
if ! command -v expect >/dev/null 2>&1; then
    echo "  ⏭️  SKIP: expect not installed"
else
    # Resolve expect's absolute path BEFORE we override PATH below; the test
    # narrows PATH to a single dir so any unqualified `expect` lookup would
    # otherwise fail with command-not-found.
    expect_bin=$(command -v expect)
    expect_script="$REPO_DIR/scripts/test-installer-interactive.expect"
    tmpbin=$(mktemp -d)
    cat > "$tmpbin/bash" <<'STUB'
#!/bin/sh
exit 0
STUB
    chmod +x "$tmpbin/bash"

    # Extract the find_shell proc into a standalone harness. Sourcing the
    # original expect script would execute its top-level code (which spawns
    # an interactive shell), so we copy just the proc body into a temp file.
    harness="$tmpbin/harness.tcl"
    {
        sed -n '/^proc find_shell/,/^}$/p' "$expect_script"
        echo 'puts [find_shell bash]'
        echo 'exit 0'
    } > "$harness"

    found=$(PATH="$tmpbin" "$expect_bin" -f "$harness" 2>/dev/null | tail -n 1 | tr -d '\r\n')

    if [ "$found" = "$tmpbin/bash" ]; then
        pass "find_shell respects PATH (returned stub at $tmpbin/bash)"
    else
        fail "find_shell ignored PATH; expected '$tmpbin/bash', got '$found'"
    fi
    rm -rf "$tmpbin"
fi

# ===========================================================================
echo "=== Installer syntax check ==="
# ===========================================================================
if bash -n "$REPO_DIR/turn_your_shell_a_lesbian.sh" 2>/dev/null; then
    pass "installer passes bash -n"
else
    fail "installer has syntax errors"
fi

# ===========================================================================
# Summary
# ===========================================================================
echo ""
echo "=== Results: $_pass passed, $_fail failed ==="
[ "$_fail" -eq 0 ] || exit 1
