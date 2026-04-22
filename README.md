# lesbian-shell-color

[![License: MIT](https://img.shields.io/github/license/yc1838/lesbian-shell-color)](./LICENSE)
[![Shell: Zsh](https://img.shields.io/badge/shell-zsh-blue)](https://www.zsh.org/)
[![Platform](https://img.shields.io/badge/platform-macOS%20%7C%20Linux-lightgrey)](#tested-on)
[![Release](https://img.shields.io/github/v/tag/yc1838/lesbian-shell-color?label=release)](https://github.com/yc1838/lesbian-shell-color/releases)

![Demo (Animated GIF)](./demo_lsc.gif)

A tiny Zsh prompt theme + “rainbow typewriter” effect, with an interactive installer.

![Demo (Rainbow Typewriter on Dark Theme)](./final_demo_rainbow.png)
![Demo (Purple Typing on Dark Theme)](./final_demo_purple.png)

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
- Ask for a display name (defaults to your real system username via the Zsh `%n` escape).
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

## Tested on

- macOS — `Terminal.app` (the built-in macOS terminal).
- macOS — VS Code family integrated terminals: **VS Code**, **Cursor**, **Windsurf** (any VS Code-based editor with a Zsh-backed integrated terminal).

Other terminals (iTerm2, Alacritty, Kitty, GNOME Terminal, etc.) are expected to work as long as they run Zsh and support 24-bit color, but are not officially tested yet. Reports welcome.

## Credits & Attribution

- The **transgender pride flag** colors used in this theme — light blue `#5BCEFA`, pink `#F5A9B8`, white — are from the flag designed by **Monica Helms** in 1999.
- The warm palette (reds/oranges/pinks in the dark & light themes) is inspired by the **lesbian “sunset” pride flag**, commonly attributed to **Emily Gwen** (2018).
- Flag colors are used here purely as a visual tribute; this project is not officially affiliated with or endorsed by either designer.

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

## 技术说明

- 本主题通过修改 `PROMPT` 变量来自定义提示符，并使用 ZLE 钩子 (`line-pre-redraw`) 为你的输入动态上色。
- 为了让终端 UI (TUI) 完美居中显示，安装脚本会临时将终端大小调整为 `95x24`。

## 测试过的终端

- macOS — `Terminal.app`（macOS 自带的终端）。
- macOS — VS Code 系列编辑器自带的集成终端：**VS Code**、**Cursor**、**Windsurf**（任何基于 VS Code 的编辑器，只要它的集成终端使用 Zsh）。

其他终端（iTerm2、Alacritty、Kitty、GNOME Terminal 等）理论上只要运行 Zsh 且支持 24-bit 真彩色就应该能跑起来，但目前还没有正式测试。欢迎你把测试结果反馈给我。

## 致谢 / 来源

- 本主题中使用的**跨性别骄傲旗 (transgender pride flag)** 配色 —— 浅蓝 `#5BCEFA`、粉色 `#F5A9B8`、白色 —— 来自 **Monica Helms** 于 1999 年设计的跨性别旗。
- 暖色系配色（深色 / 浅色主题里的红、橙、粉）灵感来自于 **“日落版”拉拉旗 (lesbian sunset flag)**，普遍认为由 **Emily Gwen** 于 2018 年设计。
- 这里只是出于视觉致敬使用这些旗帜的配色，本项目并未获得任何原作者的官方授权或背书。
