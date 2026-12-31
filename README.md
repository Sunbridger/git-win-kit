# git-win-kit

把 macOS 上的 git 快捷别名体系移植到 Windows 11 (PowerShell)，并附带 Apple 妙控键盘/妙控板在 Windows 下的配置说明。

## 内容

| 文件 | 说明 |
|------|------|
| `.gitconfig` | git 全局配置: 别名(`s`/`a`/`c`/`cm`/`ca`/`l`/`d`/`last`)、颜色、diff/log 行为 |
| `git_ai_commit.ps1` | AI 提交助手: 分析变更 → 生成 Conventional Commits 中文提交信息 → 交互确认 → `git add . && git commit`(PowerShell 版,依赖 `claude` CLI) |
| `install.md` | Windows 端完整安装步骤(约 5 分钟) |

## Apple 外设配置

| 文件 | 说明 |
|------|------|
| `magic-keyboard/README.md` | Apple 妙控键盘（中/英键）在 Windows 下使用 PowerToys 的键位映射说明 |
| `magic-trackpad/README.md` | Apple 妙控板 2（USB，AMD64）Windows 10/11 Precision Touchpad 驱动下载与安装说明 |

## 快速开始

```powershell
g s        # git status
g push     # git push
g ai       # AI 生成 commit message 并提交
```

安装见 [install.md](install.md)。

## 依赖

- **Windows 10 / 11**(不支持 Win7/8: claude CLI、Git for Windows 2.46+、winget 均要求 Win10+)
- PowerShell 5.1+(推荐 Windows Terminal / PowerShell 7)
- [Git for Windows](https://git-scm.com/download/win)
- [Claude CLI](https://docs.anthropic.com/en/docs/claude-code)
