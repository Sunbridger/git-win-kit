# git-win-kit

Windows 10 / 11 开发环境配置与使用说明：Git 快捷别名、WezTerm 终端、PowerShell 提示符、Claude Code 设置，以及 Apple 妙控键盘 / 妙控板在 Windows 下的配置。

## 组件

| 目录 | 内容 |
|------|------|
| [`git/`](git/README.md) | Git 全局别名（仅 `[alias]`）、PowerShell 的 `g` 命令、`g ai` AI 提交助手与安装步骤 |
| [`wezterm/`](wezterm/README.md) | WezTerm 配置：Catppuccin Mocha 主题、JetBrains Mono 字体、集成标签顶栏和新标签 `+` |
| [`powershell/`](powershell/README.md) | Windows PowerShell profile：`g` 函数与 Oh My Zsh `robbyrussell` 风格彩色提示符 |
| [`claude/`](claude/README.md) | Claude Code 全局设置模板与状态栏脚本：文件放置位置、凭据脱敏说明和离线使用限制 |
| [`magic-keyboard/`](magic-keyboard/README.md) | Apple 妙控键盘在 Windows 下使用 PowerToys 的键位映射说明 |
| [`magic-trackpad/`](magic-trackpad/README.md) | Apple 妙控板 2 驱动：上游稳定版 v2.3.1 的官方下载地址、校验值和安装说明（仓库不保存二进制） |
| [`vscode-ext/`](vscode-ext/README.md) | VS Code 扩展离线包：Code Translate 1.0.20 ZIP（内含原始 VSIX） |

## 文件放置位置

下表是各仓库文件在 Windows 中的默认生效位置。请把 `<你的用户名>` 替换为实际 Windows 用户名；**仓库目录本身不是生效位置**，需要按组件 README 复制或合并。

| 仓库中的文件 | Windows 放置位置 | 说明 |
|------|------|------|
| `wezterm\.wezterm.lua` | `C:\Users\<你的用户名>\.wezterm.lua` | WezTerm 启动时读取 |
| `git\.gitconfig` | `C:\Users\<你的用户名>\.gitconfig` | 已有配置时只合并 `[alias]` 段，不要覆盖；没有配置时可直接复制 |
| `git\git_ai_commit.ps1` | `C:\Users\<你的用户名>\git_ai_commit.ps1` | `g ai` 会在这里查找；仅使用别名时可不安装 |
| `powershell\Microsoft.PowerShell_profile.ps1` | `C:\Users\<你的用户名>\Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1` | Windows PowerShell 5.1 的 profile；已有内容时只合并标记段 |
| `claude\settings.json` | `C:\Users\<你的用户名>\.claude\settings.json` | 脱敏模板：复制前替换 API Key 与状态栏路径占位符；已有配置先备份并合并 |
| `claude\statusline.ps1` | `C:\Users\<你的用户名>\.claude\statusline.ps1` | 状态栏脚本，由 `settings.json` 的 `statusLine` 引用 |

> 如果 `Documents` 被 OneDrive 接管，PowerShell profile 的实际路径可能不同；请在 **Windows PowerShell** 中执行 `$PROFILE`，以输出为准。PowerShell 7 的 profile 默认位于 `C:\Users\<你的用户名>\Documents\PowerShell\Microsoft.PowerShell_profile.ps1`，使用它时还需要把 WezTerm 的 `default_prog` 改为 `pwsh.exe`。
>
> profile 脚本通过 `[Environment]::GetFolderPath('UserProfile')` 获取当前用户目录，不依赖外部环境变量。下方组件 README 命令中的 `$userProfile = 'C:\Users\你的用户名'` 是占位变量，请改为你的实际用户目录。
>
> `claude\settings.json` 是脱敏模板，不包含真实 API 令牌；不要直接覆盖已有的本地 Claude Code 配置。

## 快速开始

推荐按顺序安装：

1. **Git 别名与 `g` 命令**：见 [git/README.md](git/README.md)。
2. **PowerShell 提示符**：见 [powershell/README.md](powershell/README.md)。
3. **WezTerm 外观与标签栏**：见 [wezterm/README.md](wezterm/README.md)。
4. **Claude Code 设置与状态栏**：见 [claude/README.md](claude/README.md)。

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
- Claude Code 当前配置指向 DeepSeek 远程 API，模型请求和 `g ai` 需要联网；详见 [claude/README.md](claude/README.md)。
- `claude/settings.json` 将权限模式设为 `bypassPermissions` 并跳过危险模式确认提示，会绕过日常权限确认；请只在信任的环境中使用，详见 [claude/README.md](claude/README.md)。
- 各组件目录内都有自己的 README，包含安装、验证和注意事项。
