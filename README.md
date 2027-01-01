# git-win-kit

Windows 10 / 11 开发环境配置与使用说明：Git 快捷别名、WezTerm 终端、PowerShell 提示符，以及 Apple 妙控键盘 / 妙控板在 Windows 下的配置。

## 组件

| 目录 | 内容 |
|------|------|
| [`git/`](git/README.md) | Git 全局别名（仅 `[alias]`）、`g` 命令（PowerShell / CMD）、`g ai` AI 提交助手与安装步骤 |
| [`wezterm/`](wezterm/README.md) | WezTerm 配置：Catppuccin Mocha 主题、JetBrains Mono 字体、集成标签顶栏和新标签 `+` |
| [`powershell/`](powershell/README.md) | Windows PowerShell profile：`g` 函数与 Oh My Zsh `robbyrussell` 风格彩色提示符 |
| [`magic-keyboard/`](magic-keyboard/README.md) | Apple 妙控键盘在 Windows 下使用 PowerToys 的键位映射说明 |
| [`magic-trackpad/`](magic-trackpad/README.md) | Apple 妙控板 2（USB，AMD64）Windows 10 / 11 Precision Touchpad 驱动下载与安装说明 |

## 快速开始

推荐按顺序安装：

1. **Git 别名与 `g` 命令**：见 [git/README.md](git/README.md)。
2. **PowerShell 提示符**：见 [powershell/README.md](powershell/README.md)。
3. **WezTerm 外观与标签栏**：见 [wezterm/README.md](wezterm/README.md)。

常用命令：

```powershell
g s                  # git status
g cm "提交信息"      # git commit -m
g l                  # 图形化日志
g ai                 # Claude 生成中文提交信息，确认后提交
```

## 依赖

- Windows 10 / 11
- PowerShell 5.1 或更高版本（Windows PowerShell 5.1 已实测）
- [Git for Windows](https://git-scm.com/download/win)
- [WezTerm](https://wezterm.org/)（使用 `wezterm/` 配置时）
- JetBrains Mono 字体（使用 `wezterm/` 配置时）
- [Claude CLI](https://docs.anthropic.com/en/docs/claude-code)（仅 `g ai` 需要）

## 说明

- `git/.gitconfig` 只保留 `[alias]` 段，不包含用户名、邮箱、凭据、颜色等设置；合并到已有配置时不会覆盖个人设置。
- `g ai` 需要先登录 Claude CLI；确认后它会执行 `git add .` 和 `git commit --no-verify`，使用前请确认整个工作区都是要提交的内容。
- 各组件目录内都有自己的 README，包含安装、验证和注意事项。
