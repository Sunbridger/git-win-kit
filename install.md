# Windows 11 安装步骤

> **系统要求**: Windows 10 或 11。不支持 Win7/8 ——
> claude CLI 要求 Win10+,Git for Windows 2.46 起已放弃 Win7/8,winget 仅 Win10 1809+。

全程在 **PowerShell** 中操作。预计 5 分钟。

## 1. 安装 Git for Windows

```powershell
winget install --id Git.Git -e --source winget
```

装完后 **重新打开一个 PowerShell 窗口**(让 PATH 生效),验证:

```powershell
git --version
```

## 2. 安装 claude CLI

方式 A(推荐,原生安装):

```powershell
irm https://claude.ai/install.ps1 | iex
```

方式 B(npm,需已装 Node.js):

```powershell
npm install -g @anthropic-ai/claude-code
```

装完重开窗口,验证并登录:

```powershell
claude --version
claude   # 首次运行按提示登录
```

## 3. 下载本仓库

任选一种:

- **浏览器**: 打开仓库页 → `Code` → `Download ZIP` → 解压
- **命令行**(第 1 步装好 git 后):

```powershell
git clone https://github.com/Sunbridger/git-win-kit.git
```

以下假设解压/克隆到了 `~\Downloads\git-win-kit`,路径不同请自行替换。

## 4. 复制配置文件

```powershell
# 若已有 .gitconfig,先备份
if (Test-Path $HOME\.gitconfig) { Copy-Item $HOME\.gitconfig $HOME\.gitconfig.bak }

Copy-Item $HOME\Downloads\git-win-kit\.gitconfig $HOME\.gitconfig
Copy-Item $HOME\Downloads\git-win-kit\git_ai_commit.ps1 $HOME\git_ai_commit.ps1

# 若第 3 步是浏览器下载 ZIP(文件带网络标记),必须解除封锁,否则脚本被拒绝运行:
Unblock-File $HOME\git_ai_commit.ps1
```

## 5. 允许运行本地脚本

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

## 6. 导入 g 函数到 PowerShell profile

一键执行(整段复制粘贴):

```powershell
if (!(Test-Path $PROFILE)) { New-Item -ItemType File -Path $PROFILE -Force | Out-Null }
Add-Content $PROFILE 'function g { if ($args[0] -eq ''ai'') { & "$HOME\git_ai_commit.ps1" } else { git @args } }'
```

> 原理: `g s` / `g push` 等直接透传给 git(走 .gitconfig 里的别名);
> `g ai` 被拦截,转为运行 `~\git_ai_commit.ps1`。

## 7. 验证

**重开 PowerShell 窗口**,进入任意 git 仓库:

```powershell
g s          # = git status(带颜色别名)
g l          # = git log 图形化
g push       # = git push
g ai         # AI 分析变更 → 生成中文 commit message → 确认提交
```

## 常见问题

| 现象 | 原因 / 解决 |
|------|------------|
| `g` 不是可识别的命令 | 第 6 步没生效:确认 `notepad $PROFILE` 里有 g 函数,且重开了窗口 |
| 运行脚本报"禁止运行脚本" | 执行第 5 步 `Set-ExecutionPolicy` |
| `g ai` 提示未找到 claude | 第 2 步没装好,或没重开窗口 |
| 中文输出乱码 | 建议使用 Windows Terminal;脚本已内置 UTF-8 设置 |
| commit 时提示 Please tell me who you are | `.gitconfig` 没复制成功,检查 `git config --global user.name` |
| 不想明文存密码 | 编辑 `~\.gitconfig`,把 `credential.helper = store` 改为 `manager` |

## 与 Mac 版的差异

- 无 `gum` 动画/菜单: 选择用 `Read-Host` 输入数字,颜色用 `Write-Host`
- 无 `n` Node 版本切换: 直接使用 PATH 中的 `claude`
- claude 调用改为 stdin 管道: 规避 Windows 命令行 32K 长度限制
- 其余逻辑(排除文件、>800/>2000 行降级、message 提取、提交流程)与 bash 版一致
