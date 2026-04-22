# lesbian-shell-color

A tiny Zsh prompt theme + “rainbow typewriter” effect, with an interactive installer.

This repo contains:

- `turn_your_shell_a_lesbian.sh`: interactive installer/uninstaller (adds/removes a block in `~/.zshrc`).
- `lesbiancolor.sh`: the actual Zsh theme file (prompt + ZLE hook).

## Requirements

- Zsh (because the theme relies on Zsh prompt + ZLE).
- `perl` (used by the installer to cleanly remove previous install blocks from `~/.zshrc`).
- macOS/Linux terminal that supports 24-bit color.

## Install

1. Clone this repo.
2. Run the installer:

```bash
bash ./turn_your_shell_a_lesbian.sh
```

3. Restart your terminal, or apply immediately:

```bash
source ~/.zshrc
```

The installer will:

- Ask you to choose language (English/中文).
- Let you preview styles (dark/light, rainbow typing on/off, input color).
- Ask for a display name (defaults to your real user via `%n`).
- Append a configuration block to `~/.zshrc` that exports:

- `PRIDE_THEME_MODE`
- `PRIDE_THEME_USER`
- `RAINBOW_TYPING`
- `PRIDE_INPUT_COLOR`

…and then `source`s `lesbiancolor.sh` using its absolute path.

## Uninstall

Run:

```bash
bash ./turn_your_shell_a_lesbian.sh --back
```

Then restart your terminal or:

```bash
source ~/.zshrc
```

## Manual install (advanced)

If you don’t want the installer, you can source `lesbiancolor.sh` yourself.

Example (add to `~/.zshrc`):

```bash
export PRIDE_THEME_MODE="dark"     # "dark" or "light"
export PRIDE_THEME_USER="%n"       # or a fixed string like "lilith"
export RAINBOW_TYPING="on"         # "on" or "off"
export PRIDE_INPUT_COLOR="purple"  # "purple" or "default"
source "/absolute/path/to/lesbiancolor.sh"
```

## Runtime toggles

Once installed:

- `rainbow-on`: enable rainbow typewriter
- `rainbow-off`: disable rainbow typewriter

## Notes

- This theme modifies your prompt via `PROMPT` and uses a ZLE hook (`line-pre-redraw`) to colorize your input.
- The installer resizes the terminal to `95x24` to fit its TUI.

---

# 中文说明

这是一个 Zsh 终端主题 + “彩虹打字机”输入效果，并带有交互式安装脚本。

仓库内容：

- `turn_your_shell_a_lesbian.sh`：交互式安装/卸载脚本（会在 `~/.zshrc` 里追加/移除一段配置）。
- `lesbiancolor.sh`：真正的主题文件（包含 Prompt 与 ZLE 输入上色 Hook）。

## 环境要求

- Zsh（主题依赖 Zsh 的 prompt 与 ZLE）。
- `perl`（安装脚本用它来从 `~/.zshrc` 中干净移除旧的安装段落）。
- 支持 24-bit 真彩色的终端（macOS/Linux 一般都没问题）。

## 安装

1. 先把本仓库 clone 到本地。
2. 运行安装脚本：

```bash
bash ./turn_your_shell_a_lesbian.sh
```

3. 重启终端，或立刻生效：

```bash
source ~/.zshrc
```

安装脚本会：

- 让你选择语言（English/中文）。
- 预览并选择风格（深色/浅色、是否开启彩虹打字机、输入颜色）。
- 询问你希望显示的用户名（默认 `%n`）。
- 在 `~/.zshrc` 中写入配置并设置：

- `PRIDE_THEME_MODE`
- `PRIDE_THEME_USER`
- `RAINBOW_TYPING`
- `PRIDE_INPUT_COLOR`

并用绝对路径 `source` 主题文件 `lesbiancolor.sh`。

## 卸载

运行：

```bash
bash ./turn_your_shell_a_lesbian.sh --back
```

然后重启终端或执行：

```bash
source ~/.zshrc
```

## 手动安装（进阶）

如果你不想用安装脚本，可以自己在 `~/.zshrc` 里写：

```bash
export PRIDE_THEME_MODE="dark"     # "dark" 或 "light"
export PRIDE_THEME_USER="%n"       # 或固定字符串，例如 "lilith"
export RAINBOW_TYPING="on"         # "on" 或 "off"
export PRIDE_INPUT_COLOR="purple"  # "purple" 或 "default"
source "/absolute/path/to/lesbiancolor.sh"
```

## 使用中的开关

安装后可用：

- `rainbow-on`：开启彩虹打字机
- `rainbow-off`：关闭彩虹打字机
