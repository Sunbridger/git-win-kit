# PowerShell 提示符与 `g` 命令

Windows PowerShell 的 profile，提供：

- `g` 命令：除 `ai` 外，其他参数原样传给 Git；
- 将当前用户目录下的 `.local\bin`（默认 `C:\Users\<你的用户名>\.local\bin`）加入当前 PowerShell 会话的 `PATH`，用于 Claude Code 原生安装；
- Oh My Zsh `robbyrussell` 风格的彩色 Git 提示符。

## 文件

| 文件 | Windows 放置位置 | 说明 |
|------|------|------|
| `Microsoft.PowerShell_profile.ps1` | `C:\Users\<你的用户名>\Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1` | Windows PowerShell 5.1 用户 profile（已在 Windows PowerShell 5.1 实测） |

## 提示符效果

```text
➜  repo git:(feature/demo) ✗
```

颜色与状态：

| 元素 | 颜色 / 行为 |
|------|------------|
| `➜` | 上一条命令成功时为绿色，失败时为红色 |
| 当前文件夹 | 青色；只显示最后一级目录名，用户主目录显示 `~` |
| `git:(` 与 `)` | 蓝色 |
| 分支名 | 红色 |
| `✗` | 工作区有改动或未跟踪文件时为黄色；干净时不显示 |

- 非 Git 目录只显示箭头和当前文件夹名。
- 分离 HEAD 时，分支位置显示短提交哈希。
- 通过 `g` 或直接输入 `git ...` 都能使用；提示符每次渲染都会调用 Git 查询分支与状态，在超大仓库中可能有轻微延迟。

## 新 Windows 上放在哪里？

本仓库的 WezTerm 配置使用 `powershell.exe`（Windows PowerShell 5.1），因此该 profile 应放到当前用户的 Windows PowerShell profile 路径：

```text
C:\Users\<你的用户名>\Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1
```

- 仓库里的源文件是 `powershell\Microsoft.PowerShell_profile.ps1`，复制到上述位置后文件名保持不变。
- 如果 `Documents` 已被 OneDrive 接管，实际路径可能不同；请在 **Windows PowerShell** 中执行 `$PROFILE`，以输出的路径为准。
- PowerShell 7（`pwsh.exe`）的默认路径是 `C:\Users\<你的用户名>\Documents\PowerShell\Microsoft.PowerShell_profile.ps1`。如果只在 PowerShell 7 中使用，需要把文件复制到该路径，并把 WezTerm 的 `default_prog` 改为 `pwsh.exe`；如果两种 PowerShell 都使用，可以分别复制到各自的 `$PROFILE`。
- 下面安装命令中的 `.\powershell\...` 均假设当前目录是克隆后的仓库根目录。
- profile 内部通过 `[Environment]::GetFolderPath('UserProfile')` 获取当前用户目录，不依赖外部环境变量。

## 安装

要求：Windows PowerShell 5.1+、Git for Windows；如果要使用 `g ai`，还需要按 [git/README.md](../git/README.md) 把 `git/git_ai_commit.ps1` 安装到 `C:\Users\<你的用户名>\git_ai_commit.ps1`。

先备份已有 profile：

```powershell
$profileDir = Split-Path -Parent $PROFILE
if (-not (Test-Path $profileDir)) { New-Item -ItemType Directory -Path $profileDir | Out-Null }
if (Test-Path $PROFILE) {
    Copy-Item $PROFILE "$PROFILE.bak-$(Get-Date -Format yyyyMMdd-HHmmss)"
}
```

**没有现成 profile 时**，直接复制仓库中的文件：

```powershell
Copy-Item .\powershell\Microsoft.PowerShell_profile.ps1 $PROFILE -Force
Unblock-File $PROFILE
```

**已有 profile 时不要覆盖**：打开 `$PROFILE` 和 `powershell\Microsoft.PowerShell_profile.ps1`，将下面两段完整合并进去：

```text
# >>> git-win-kit >>>
...
# <<< git-win-kit <<<

# >>> git-win-kit prompt >>>
...
# <<< git-win-kit prompt <<<
```

允许运行本地脚本：

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

新开一个 PowerShell 标签或窗口即可生效；不想新开窗口时运行：

```powershell
. $PROFILE
```

## 依赖与兼容性

- 已在 Windows PowerShell 5.1 中验证，包括分支颜色、干净 / 脏状态、成功 / 失败箭头、首次启动就显示分支，以及不破坏 `$LASTEXITCODE`。
- 提示符颜色依赖终端的 ANSI 配色；在 [WezTerm 配置](../wezterm/README.md) 的 Catppuccin Mocha 主题下会显示为对应的柔和色系。
- `g ai` 需要先登录 Claude CLI；确认后会执行 `git add .` 并提交，详见 [git/README.md](../git/README.md)。
