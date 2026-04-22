# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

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

[Unreleased]: https://github.com/yc1838/lesbian-shell-color/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/yc1838/lesbian-shell-color/releases/tag/v1.0.0
