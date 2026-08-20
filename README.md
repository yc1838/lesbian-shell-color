

# lesbian-shell-color

[![License: MIT](https://img.shields.io/github/license/yc1838/lesbian-shell-color)](./LICENSE)
[![Shells: Zsh | Bash | Fish](https://img.shields.io/badge/shells-zsh%20%7C%20bash%20%7C%20fish-blue)](#requirements)
[![Platform](https://img.shields.io/badge/platform-macOS%20%7C%20Linux-lightgrey)](#tested-on)
[![Release](https://img.shields.io/github/v/tag/yc1838/lesbian-shell-color?label=release)](https://github.com/yc1838/lesbian-shell-color/releases)

![Demo (Animated GIF)](./demo_lsc.gif)

A tiny pride-flag-themed prompt + “rainbow typewriter” input effect, with an interactive installer. Works on **zsh, bash, and fish**.

![Demo (Rainbow Typewriter on Dark Theme)](./final_demo_rainbow.png)
![Demo (Purple Typing on Dark Theme)](./final_demo_purple.png)

## Smoke test (no dotfile changes)

Want to try the theme in a given shell without modifying any rc file? Use the bundled smoke-test script:

```bash
./scripts/smoke-test.sh bash           # bash (auto-detects ble.sh if installed)
./scripts/smoke-test.sh fish           # fish
./scripts/smoke-test.sh zsh            # zsh in an isolated session
./scripts/smoke-test.sh bash --mode=light --input=default
```

It launches the requested shell interactively with the theme sourced and the config env vars set, then drops you back to your original shell when you `exit`. Your real `~/.zshrc` / `~/.bashrc` / fish config are never touched.

## Shell support matrix

| Feature | zsh | bash | fish |
| --- | --- | --- | --- |
| Colored prompt | ✅ native | ✅ native | ✅ native |
| Per-word rainbow as-you-type | ✅ via ZLE | ✅ via [`ble.sh`](https://github.com/akinomyoga/ble.sh) (optional dep) | ⚠️ per-token approximation via `fish_color_*` (fish's line editor is not user-extensible) |
| Runtime `rainbow-on` / `rainbow-off` | ✅ | ✅ | ✅ |

> **Note on fish:** fish's line editor is compiled into the fish binary and does not expose a hook to recolor arbitrary ranges of the typed buffer. The fish port therefore approximates the effect by coloring different *token types* (commands, params, strings, options, …) with different pride-flag colors. It's a rainbow-flavored highlight, not a true per-word rainbow. See [Why fish can't do full parity](#why-fish-cant-do-full-parity) below.

### Why fish can't do full parity

zsh exposes the **Z-Line Editor (ZLE)**, which lets us register a `line-pre-redraw` hook that runs on every keystroke. We use `region_highlight` from inside that hook to colorize each character as the user types — that's how the per-word rainbow works on zsh.

bash has no equivalent hook in plain Readline. The community project [`ble.sh`](https://github.com/akinomyoga/ble.sh) replaces Readline with a pure-bash line editor and exposes a `ble-face` system; the bash port re-faces the standard ble.sh syntax classes (`command_function`, `command_builtin`, `syntax_quoted`, …) with our pride palette. With ble.sh you get a multi-color, rainbow-flavored typing experience; without it, you get a colored prompt only.

fish ships its own line editor compiled into the fish binary. There is no user-extensible per-keystroke hook, no `region_highlight`-equivalent, and no public API for "color characters N..M of the current buffer." The closest user-controllable knobs are the `fish_color_*` variables, which only let you choose **one color per token category** (command vs. parameter vs. string vs. option …). The fish port assigns a different pride-flag color to each token category — a rainbow-*flavored* highlight, not a true per-word rainbow. Fixing this fully would require patching fish's C++ source.

## Requirements

- One of: **zsh**, **bash**, or **fish**.
- `perl` (used by the installer to cleanly remove previous install blocks from your rc file).
- A terminal that supports 24-bit color (all modern macOS/Linux terminals do).
- **Bash users who want the full rainbow typewriter:** install [`ble.sh`](https://github.com/akinomyoga/ble.sh) and load it in your `~/.bashrc` *before* sourcing our theme. Without `ble.sh`, bash still gets the colored prompt but not the per-word input coloring — that's a bash limitation, not ours.

## Install

1. Clone this repo.
2. Run the installer (it auto-detects your login shell via `$SHELL`):

```bash
bash ./turn_your_shell_a_lesbian.sh
```

To force a specific shell (useful if `$SHELL` disagrees with what you actually use):

```bash
bash ./turn_your_shell_a_lesbian.sh --shell=bash    # or --shell=zsh / --shell=fish
```

3. Restart your terminal, or apply immediately:

```bash
source ~/.zshrc                          # zsh
source ~/.bashrc                         # bash
source ~/.config/fish/config.fish        # fish (run from inside fish)
```

## Uninstall

Run:

```bash
bash ./turn_your_shell_a_lesbian.sh --back
```

This strips the Pride Shell block from **all** of `~/.zshrc`, `~/.bashrc`, and `~/.config/fish/config.fish` (whichever contain it). Then restart your terminal.

## Manual install (advanced)

If you don’t want the installer, source the shell-specific theme file yourself.

**zsh** — add to `~/.zshrc`:

```bash
export PRIDE_THEME_MODE="dark"     # "dark" or "light"
export PRIDE_THEME_USER="%n"       # or a fixed string like "lilith"
export RAINBOW_TYPING="on"         # "on" or "off"
export PRIDE_INPUT_COLOR="purple"  # "purple" or "default"
source "/absolute/path/to/lesbiancolor.sh"
```

**bash** — add to `~/.bashrc`:

```bash
# (Optional, for full rainbow typewriter: load ble.sh first)
# source "/path/to/ble.sh"

export PRIDE_THEME_MODE="dark"
export PRIDE_THEME_USER='\u'       # bash prompt escape for username
export RAINBOW_TYPING="on"
export PRIDE_INPUT_COLOR="purple"
source "/absolute/path/to/lesbiancolor.bash"
```

**fish** — add to `~/.config/fish/config.fish`:

```fish
set -gx PRIDE_THEME_MODE dark
set -gx PRIDE_THEME_USER (whoami)
set -gx RAINBOW_TYPING on
set -gx PRIDE_INPUT_COLOR purple
source "/absolute/path/to/lesbiancolor.fish"
```

## Runtime toggles

Once installed:

- `rainbow-on`: enable rainbow typewriter
- `rainbow-off`: disable rainbow typewriter

## Known issues

| Issue | Workaround |
| --- | --- |
| **VS Code / Cursor / Windsurf integrated terminal**: running the installer from inside **fish** may cause the menu to freeze or input to garble. | Run the installer in **macOS Terminal.app** (or any standalone terminal) instead. The installed theme itself works fine in IDE terminals afterwards. |
| The installer temporarily resizes the terminal to `95×24`. | If your window manager overrides this, just make the terminal ≥ 95 columns wide manually. |

## Tested on

| Shell | macOS Terminal.app | VS Code / Cursor / Windsurf | iTerm2 / Alacritty / Kitty |
| --- | --- | --- | --- |
| zsh | ✅ | ✅ | Expected to work |
| bash | ✅ | ✅ | Expected to work |
| fish | ✅ | ✅ theme, ⚠️ installer (see above) | Expected to work |

Any terminal with 24-bit color support should work.

## Running the tests

For contributors. The repo ships three test layers:

```bash
# 1. Logic tests (no PTY) — strip-block regex, palette consistency, syntax check.
./scripts/test-logic.sh

# 2. Interactive end-to-end installer test (requires `expect`).
#    Spawns each parent shell under a PTY with HOME=$(mktemp -d) and walks
#    the entire menu flow, asserting the success message at the end.
./scripts/test-installer-interactive.expect bash
./scripts/test-installer-interactive.expect zsh
./scripts/test-installer-interactive.expect fish

# 3. Full suite (combines both layers).
./scripts/test-all.sh
```

The interactive test never touches your real `~/.zshrc` / `~/.bashrc` / fish config — it points `$HOME` at a throwaway temp directory and cleans it up on exit.

## Credits & Attribution

- The **transgender pride flag** colors used in this theme — light blue `#5BCEFA`, pink `#F5A9B8`, white — are from the flag designed by **Monica Helms** in 1999.
- The warm palette (reds/oranges/pinks in the dark & light themes) is inspired by the **lesbian “sunset” pride flag**, commonly attributed to **Emily Gwen** (2018).
- Flag colors are used here purely as a visual tribute; this project is not officially affiliated with or endorsed by either designer.

---

# 中文说明

这是一个 Zsh 终端主题 + “彩虹打字机”输入效果，并带有交互式安装脚本。

仓库内容：

- `turn_your_shell_a_lesbian.sh`：交互式安装/卸载脚本（会在 `~/.zshrc`、`~/.bashrc` 或 `~/.config/fish/config.fish` 里追加/移除一段配置）。
- `lesbiancolor.sh`：真正的主题文件（包含 Prompt 与 ZLE 输入上色 Hook）。

## 环境要求

- **zsh**、**bash** 或 **fish** 中的任意一个。
- `perl`（安装脚本用它来干净移除旧的安装段落）。
- 支持 24-bit 真彩色的终端（macOS/Linux 一般都没问题）。
- 注意：**bash 用户如果希望完整的彩虹打字机效果**，需要额外安装 [`ble.sh`](https://github.com/akinomyoga/ble.sh)，并在 `~/.bashrc` 中在 source 本主题之前 source `ble.sh`。不装 `ble.sh` 的话，bash 下只有彩色提示符，没有按单词彩虹化的输入——这是 bash 本身的限制，不是我们的 bug。
- 注意：**fish** 因为其行编辑器编译在 C++ 二进制里、不对用户开放逐键重染色接口，所以我们只能用 `fish_color_*` 提供一个**按 token 类型着色**的彩虹风近似（命令一种颜色、参数一种颜色、引号字符串一种颜色…），不是真正的逐词彩虹。

## 安装

1. 先把本仓库 clone 到本地。
2. 运行安装脚本（会通过 `$SHELL` 自动检测你在用的 shell）：

```bash
bash ./turn_your_shell_a_lesbian.sh
```

想强制指定 shell（假如你实际用的和 `$SHELL` 不一致）：

```bash
bash ./turn_your_shell_a_lesbian.sh --shell=bash    # 或 --shell=zsh / --shell=fish
```

3. 重启终端，或立刻生效：

```bash
source ~/.zshrc                          # zsh
source ~/.bashrc                         # bash
source ~/.config/fish/config.fish        # fish（在 fish 里执行）
```

## 卸载

运行：

```bash
bash ./turn_your_shell_a_lesbian.sh --back
```

会从 `~/.zshrc`、`~/.bashrc`、`~/.config/fish/config.fish` 中**全部**清理掉 Pride Shell 的配置块（哪个文件里有就清哪个），然后重启终端即可。

## 手动安装（进阶）

**zsh** — 写入 `~/.zshrc`：

```bash
export PRIDE_THEME_MODE="dark"     # "dark" 或 "light"
export PRIDE_THEME_USER="%n"       # 或固定字符串，例如 "lilith"
export RAINBOW_TYPING="on"         # "on" 或 "off"
export PRIDE_INPUT_COLOR="purple"  # "purple" 或 "default"
source "/absolute/path/to/lesbiancolor.sh"
```

**bash** — 写入 `~/.bashrc`：

```bash
# （可选，如需完整彩虹打字机效果，先 source ble.sh）
# source "/path/to/ble.sh"

export PRIDE_THEME_MODE="dark"
export PRIDE_THEME_USER='\u'       # bash 用户名转义
export RAINBOW_TYPING="on"
export PRIDE_INPUT_COLOR="purple"
source "/absolute/path/to/lesbiancolor.bash"
```

**fish** — 写入 `~/.config/fish/config.fish`：

```fish
set -gx PRIDE_THEME_MODE dark
set -gx PRIDE_THEME_USER (whoami)
set -gx RAINBOW_TYPING on
set -gx PRIDE_INPUT_COLOR purple
source "/absolute/path/to/lesbiancolor.fish"
```

## 使用中的开关

安装后可用：

- `rainbow-on`：开启彩虹打字机
- `rainbow-off`：关闭彩虹打字机

## 已知问题

| 问题 | 解决方法 |
| --- | --- |
| **VS Code / Cursor / Windsurf 集成终端**：在 **fish** 里跑安装脚本可能出现菜单卡住或输入乱码。 | 改用 **macOS Terminal.app**（或其他独立终端）运行安装脚本。安装完成后，主题本身在 IDE 终端里使用没问题。 |
| 安装脚本会临时将终端调整为 `95×24`。 | 如果窗口管理器阻止了自动调整，手动把终端拉宽到 ≥ 95 列即可。 |

## 测试过的终端

| Shell | macOS Terminal.app | VS Code / Cursor / Windsurf | iTerm2 / Alacritty / Kitty |
| --- | --- | --- | --- |
| zsh | ✅ | ✅ | 预计兼容 |
| bash | ✅ | ✅ | 预计兼容 |
| fish | ✅ | ✅ 主题正常，⚠️ 安装脚本（见上） | 预计兼容 |

只要终端支持 24-bit 真彩色就能用。

## 运行测试（贡献者）

仓库提供三层测试：

```bash
# 1. 逻辑测试（无需 PTY）：strip-block 正则、配色一致性、语法检查。
./scripts/test-logic.sh

# 2. 交互式端到端安装测试（需要 `expect`）。
#    会在 PTY 下启动各 shell，把 HOME 指向 mktemp -d 临时目录，
#    跑完全部菜单流程，断言成功提示。
./scripts/test-installer-interactive.expect bash
./scripts/test-installer-interactive.expect zsh
./scripts/test-installer-interactive.expect fish

# 3. 全套（合并 1 和 2）。
./scripts/test-all.sh
```

交互式测试不会动你真实的 `~/.zshrc` / `~/.bashrc` / fish 配置 —— 它把 `$HOME` 指到一个临时目录，结束后自动清理。

## 致谢 / 来源

- 本主题中使用的**跨性别骄傲旗 (transgender pride flag)** 配色 —— 浅蓝 `#5BCEFA`、粉色 `#F5A9B8`、白色 —— 来自 **Monica Helms** 于 1999 年设计的跨性别旗。
- 暖色系配色（深色 / 浅色主题里的红、橙、粉）灵感来自于 **“日落版”拉拉旗 (lesbian sunset flag)**，普遍认为由 **Emily Gwen** 于 2018 年设计。
- 这里只是出于视觉致敬使用这些旗帜的配色，本项目并未获得任何原作者的官方授权或背书。
