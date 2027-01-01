# Git 快捷别名与 AI 提交助手

把常用的 Git 操作映射为短命令，并在 PowerShell / CMD 中通过 `g` 使用；可选 `g ai` 借助 Claude CLI 生成中文提交信息。

## 文件

| 文件 | Windows 放置位置 | 说明 |
|------|------|------|
| `.gitconfig` | `C:\Users\<你的用户名>\.gitconfig` | Git 全局别名，**只包含 `[alias]` 段** |
| `git_ai_commit.ps1` | `C:\Users\<你的用户名>\git_ai_commit.ps1` | AI 提交助手（Windows PowerShell 5.1+，依赖 `claude` CLI） |
| `g.cmd` | 任意在 `PATH` 中的目录，例如 `C:\Users\<你的用户名>\AppData\Roaming\npm\g.cmd` | 可选的 CMD 启动器，让 CMD 也能使用 `g` 和 `g ai` |

## 别名

| 命令 | 等价操作 |
|------|----------|
| `git s` | `git status` |
| `git a` | `git add .` |
| `git c` | `git checkout` |
| `git cm <message>` | `git commit -m <message>` |
| `git ca` | `git commit --amend --no-edit` |
| `git l` | `git log --graph --decorate --oneline --all` |
| `git d` | `git diff` |
| `git last` | `git log -1 HEAD` |

> `.gitconfig` 只包含 `[alias]` 段，不包含 `user.name`、邮箱、凭据 helper、颜色、diff、log 等设置。这样合并到已有的 `C:\Users\<你的用户名>\.gitconfig` 时不会覆盖个人配置。

## 安装

以下命令在仓库根目录执行。

### 1. 安装 Git

```powershell
winget install --id Git.Git -e --source winget
```

重新打开一个 PowerShell 窗口后验证：

```powershell
git --version
```

### 2. 合并 Git 别名

先备份已有配置，再选择复制或手动合并：

```powershell
$repo = (Get-Location).Path
# 将下一行路径改为你的实际 Windows 用户目录
$userProfile = 'C:\Users\你的用户名'
$config = Join-Path $userProfile '.gitconfig'

if (Test-Path $config) {
    Copy-Item $config "$config.bak-$(Get-Date -Format yyyyMMdd-HHmmss)"
}

# 没有旧配置时可直接复制
if (-not (Test-Path $config)) {
    Copy-Item (Join-Path $repo 'git\.gitconfig') $config
}
else {
    # 已有配置时不要覆盖：打开配置，把 git/.gitconfig 的 [alias] 段合并进去
    notepad $config
}
```

如果还没有全局 Git 身份，请自行设置：

```powershell
git config --global user.name "你的名字"
git config --global user.email "你的邮箱"
```

### 3. 安装 AI 提交助手

该文件应放到 `C:\Users\<你的用户名>\git_ai_commit.ps1`，`g` 函数会在这个位置查找：

```powershell
# 将下一行路径改为你的实际 Windows 用户目录
$userProfile = 'C:\Users\你的用户名'
Copy-Item .\git\git_ai_commit.ps1 (Join-Path $userProfile 'git_ai_commit.ps1')
Unblock-File (Join-Path $userProfile 'git_ai_commit.ps1')
```

如果只需要使用别名、不需要 `g ai`，这一步可以跳过。

### 4. 配置 PowerShell 的 `g` 和提示符

`g` 函数、Claude 的 `PATH` 和彩色提示符统一放在 [powershell/README.md](../powershell/README.md) 中，请按其中步骤配置。

### 5. CMD 中使用 `g`（可选）

CMD 没有 PowerShell profile，可把 `g.cmd` 复制到 `PATH` 中的任意目录。例如使用已在 `PATH` 里的 npm 全局目录：

```powershell
# 也可以改成任意已在 PATH 中的目录
$cmdDir = 'C:\Users\你的用户名\AppData\Roaming\npm'
if (-not (Test-Path $cmdDir)) { New-Item -ItemType Directory -Path $cmdDir | Out-Null }
Copy-Item .\git\g.cmd (Join-Path $cmdDir 'g.cmd')
```

`g.cmd` 会把 `C:\Users\<你的用户名>\.local\bin` 临时加入子进程 `PATH`，以便找到 Claude Code；`g ai` 调用的脚本位置是 `C:\Users\<你的用户名>\git_ai_commit.ps1`。

### 6. 验证

重新打开 PowerShell（或 CMD）后，在任意 Git 仓库中运行：

```powershell
g --version
g s
git s
g l
```

## `g ai` 说明

- 需要安装并登录 Claude CLI。原生安装方式：

  ```powershell
  irm https://claude.ai/install.ps1 | iex
  claude --version
  claude
  ```

- `g ai` 会分析当前仓库的变更，生成 Conventional Commits 格式的中文提交信息，并询问是否确认。
- 提交信息确认后，脚本会执行 `git add .` 和 `git commit --no-verify -m <message>`。分析 diff 时会排除 `package-lock.json`、`pnpm-lock.yaml`、`*.pdf`、`dist/*`、`.next/*`，但最终 `git add .` 仍会添加所有未被忽略的文件，请只在确认整个工作区都需要提交时使用。
- 如果变更超过 800 行，会询问使用完整 diff 还是仅统计；超过 2000 行会自动退化为仅统计模式。

## 常见问题

| 现象 | 原因 / 解决 |
|------|------------|
| PowerShell 中 `g` 不是可识别的命令 | 尚未配置或加载 profile；查看 [powershell/README.md](../powershell/README.md)，然后新开窗口或运行 `. $PROFILE` |
| CMD 中 `g` 不是内部或外部命令 | 未复制 `g.cmd`，或所在目录不在 `PATH` 中；重新打开 CMD 后再试 |
| 运行脚本报“禁止运行脚本” | 执行 `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` |
| `g ai` 提示未找到 claude | 安装 Claude CLI，确认 `claude --version` 可用并重新打开终端 |
| 提交时提示 Please tell me who you are | 设置 `git config --global user.name` 和 `git config --global user.email`，或使用仓库级身份 |

## 与 macOS 原版的差异

- 无 `gum` 动画 / 菜单：选择改用 `Read-Host` 输入，颜色改用 `Write-Host`。
- 无 `n` Node 版本切换：直接使用 `PATH` 中的 `claude`。
- Claude 调用改为通过标准输入传入内容，规避 Windows 命令行约 32K 的长度限制。
- 其余逻辑（排除文件、超过 800 / 2000 行的降级、提取提交信息、提交流程）与 bash 版保持一致。
