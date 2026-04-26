#!/usr/bin/env bash
# =========================================================================
# test-all.sh — run the full test suite
#
# Usage:  ./scripts/test-all.sh
# =========================================================================

set -euo pipefail
SCRIPT_DIR="$(cd -P "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FAIL=0

echo "╭───────────────────────────────────────────╮"
echo "│  Pride Shell — Test Suite                  │"
echo "╰───────────────────────────────────────────╯"
echo ""

# --- Logic tests -----------------------------------------------------------
echo "▸ Logic tests"
if bash "$SCRIPT_DIR/test-logic.sh"; then
    echo ""
else
    FAIL=1
fi

# --- Interactive tests (expect) --------------------------------------------
for shell in bash zsh fish; do
    echo "▸ Interactive test: $shell"
    if expect "$SCRIPT_DIR/test-installer-interactive.expect" "$shell"; then
        :
    else
        echo "  ❌ Interactive test failed for $shell"
        FAIL=1
    fi
done

# --- Summary ---------------------------------------------------------------
echo ""
if [ "$FAIL" -eq 0 ]; then
    echo "✅ All tests passed."
else
    echo "❌ Some tests failed."
    exit 1
fi
