# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Fixed
- **Security:** the username prompt in the installer now single-quote-escapes its value before writing it to the rc file. Previously, a username containing a `"` character could break out of the surrounding double-quoted heredoc and inject arbitrary shell commands that would run on every new shell. The new implementation in `_sq_escape` uses the standard POSIX single-quote-escape technique (`'` → `'\''`) and the rc-file injection now uses single-quoted values throughout. The `read` call also uses `-r` so backslashes in usernames are preserved literally.
- **Uninstall corruption:** `_strip_pride_block` previously consumed the newline both **before** and **after** the sentineled block, which silently glued together the surrounding non-blank lines (e.g. `export FOO=1` + `# >>> ... <<<` + `export BAR=1` would become `export FOO=1export BAR=1` after uninstall). The regex is now anchored with the `m` flag at start-of-line and only consumes the trailing newline of the closing sentinel, leaving the preceding line intact.
- **bash/ble.sh face name:** `command_suffix` was a typo for the real ble.sh face `command_suffix_load`. The bogus name was silently swallowed by `2>/dev/null` so nothing visibly broke, but the intended r6 color was never applied to that face. Corrected.
- **Hardcoded fish path in test:** `scripts/test-installer-interactive.expect` previously hardcoded `/opt/homebrew/bin/fish`, which broke the test on Linux and on non-Homebrew macOS installs. The script now searches `$PATH` first and falls back to common Homebrew/system paths.

### Added
- README now has the `## Why fish can't do full parity` section that the in-doc link `[Why fish can't do full parity](#why-fish-cant-do-full-parity)` already pointed to (anchor was previously dangling).
- README "Running the tests" / "运行测试" section documenting `./scripts/test-logic.sh`, `./scripts/test-installer-interactive.expect`, and `./scripts/test-all.sh` for contributors.

## [1.1.0] - 2026-04-24

### Added
- **Multi-shell support**: the theme now works on **bash** and **fish** in addition to zsh.
  - `lesbiancolor.bash`: bash port. Delivers the colored prompt via `PS1` (+ `PS0` color reset). If [`ble.sh`](https://github.com/akinomyoga/ble.sh) is loaded before it, `ble-face` syntax highlight faces are remapped to the pride-flag palette for a rainbow-flavored typing experience. Without `ble.sh`, bash gets the colored prompt only (Readline has no line-pre-redraw hook).
  - `lesbiancolor.fish`: fish port. Delivers the colored prompt via `fish_prompt`, plus a per-token rainbow-flavored syntax highlight via `fish_color_*`. Fish's line editor is compiled into the fish binary and does not expose a per-keystroke buffer-recoloring hook, so true per-word rainbow-as-you-type is not possible without forking fish; this port ships the best faithful approximation.
- Installer is now **shell-aware**:
  - auto-detects the target shell via `$SHELL` (zsh / bash / fish), with a `--shell=zsh|bash|fish` override flag.
  - after the language step, shows a **shell-selection menu** with the auto-detected shell pre-selected, so users can arrow-down to install for a different shell without re-running with `--shell=`. Menu is skipped when `--shell=` is passed explicitly.
  - writes to the right rc file with the right syntax: `~/.zshrc` (`export`), `~/.bashrc` (`export`), or `~/.config/fish/config.fish` (`set -gx`).
  - sources the matching theme file (`lesbiancolor.sh` / `.bash` / `.fish`).
  - creates `~/.config/fish/` if missing for fresh fish installs.
- `--back` (uninstall) now cleans the Pride Shell block from **all three** rc files, not just `~/.zshrc`.
- `lesbiancolor.sh` now has a guard that refuses to run under non-zsh shells and points the user to the correct theme file.

### Changed
- README and Chinese section rewritten to cover the multi-shell story, including an honest "Why fish can't do full parity" explanation.
- Success-message "restart" line now prints the actual rc file for the detected shell instead of hardcoding `source ~/.zshrc`.

### Tooling
- Added `scripts/smoke-test.sh`: launches an interactive zsh / bash / fish session with the theme sourced and env vars set, without modifying any user rc file. Auto-detects Homebrew shells on macOS and auto-detects `ble.sh` at `~/.local/share/blesh/ble.sh` for the bash test.

## [1.0.0] - 2026-04-22

### Added
- Initial public release of `lesbian-shell-color`.
- `lesbiancolor.sh`: Zsh prompt theme with dark/light palettes (lesbian & trans flag inspired).
- Rainbow typewriter input effect via a ZLE `line-pre-redraw` hook.
- `rainbow-on` / `rainbow-off` runtime toggles.
- Configurable via `PRIDE_THEME_MODE`, `PRIDE_THEME_USER`, `RAINBOW_TYPING`, `PRIDE_INPUT_COLOR`.
- `turn_your_shell_a_lesbian.sh`: interactive bilingual (English / 中文) TUI installer with style preview.
- `--back` flag on the installer to cleanly uninstall.
- Config block in `~/.zshrc` is now wrapped in `# >>> pride-shell >>>` / `# <<< pride-shell <<<` sentinels for safe, deterministic removal. Legacy (unsentineled) blocks from pre-1.0 installs are still detected and cleaned up on re-install / uninstall.

[Unreleased]: https://github.com/yc1838/lesbian-shell-color/compare/v1.1.0...HEAD
[1.1.0]: https://github.com/yc1838/lesbian-shell-color/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/yc1838/lesbian-shell-color/releases/tag/v1.0.0
