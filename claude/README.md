# Claude Code 设置与状态栏

本目录保存 Claude Code 的全局设置模板，以及 `settings.json` 引用的状态栏脚本。

> `settings.json` 是**脱敏模板**，不包含真实 API 令牌。不要把本地真实令牌提交到仓库。

## 文件与放置位置

| 仓库中的文件 | Windows 放置位置 | 说明 |
|------|------|------|
| `settings.json` | `C:\Users\<你的用户名>\.claude\settings.json` | Claude Code 用户级全局设置模板 |
| `statusline.ps1` | `C:\Users\<你的用户名>\.claude\statusline.ps1` | 状态栏脚本，由 `settings.json` 的 `statusLine` 调用 |

## 配置内容

| 项目 | 值 / 作用 |
|------|-----------|
| API 地址 | `https://api.deepseek.com/anthropic`（DeepSeek 的 Anthropic 兼容端点） |
| 认证 | `ANTHROPIC_AUTH_TOKEN`，模板中为占位符，需要填入自己的 DeepSeek API Key |
| 默认模型 | `deepseek-flash[1m]` |
| Opus / Sonnet 模型 | `deepseek-flash[1m]` |
| Haiku / 子代理模型 | `deepseek-flash` |
| 推理强度 | `CLAUDE_CODE_EFFORT_LEVEL = max` |
| 自动压缩窗口 | `CLAUDE_CODE_AUTO_COMPACT_WINDOW = 786432` |
| 主题 | `auto` |
| 权限模式 | `permissions.defaultMode = bypassPermissions`（默认绕过权限确认） |
| 危险模式提示 | `skipDangerousModePermissionPrompt = true`（跳过危险模式提示） |
| 状态栏 | 通过 `powershell -NoProfile -File ...` 调用 `statusline.ps1` |

> **权限安全提示**：这份配置会把 Claude Code 的默认权限模式设为 `bypassPermissions`，并设置 `skipDangerousModePermissionPrompt = true`，因此会跳过日常权限确认和危险模式提示，工具可以在不逐项询问的情况下运行。请只在信任的机器和仓库中使用。如果不希望这样，可将 `permissions.defaultMode` 改为 `"default"`（或删除该字段）并删除 `skipDangerousModePermissionPrompt`。

`statusline.ps1` 只依赖 Windows PowerShell 5.1+，不需要 `jq`、Python 或 Node.js。它读取 Claude Code 从标准输入传入的 JSON，并显示 ANSI 彩色状态栏：模型名（青色）、当前文件夹（蓝色）以及相对完整上下文窗口的 token 使用量（如 `118k/1049k (11%)`）。使用率低于 50% 显示绿色，50%–74% 显示黄色，75% 及以上显示红色。脚本本身不访问网络。

## 安装

以下命令在仓库根目录执行；请把 `C:\Users\你的用户名` 改成你的实际 Windows 用户目录。

```powershell
$userProfile = 'C:\Users\你的用户名'
$claudeDir = Join-Path $userProfile '.claude'

if (-not (Test-Path $claudeDir)) {
    New-Item -ItemType Directory -Path $claudeDir | Out-Null
}

$settingsPath = Join-Path $claudeDir 'settings.json'

Copy-Item .\claude\statusline.ps1 (Join-Path $claudeDir 'statusline.ps1') -Force

if (Test-Path $settingsPath) {
    # 已有配置时只备份，不要覆盖真实令牌或其它个人设置
    Copy-Item $settingsPath "$settingsPath.bak-$(Get-Date -Format yyyyMMdd-HHmmss)"
    Write-Output "已保留现有 settings.json：$settingsPath"
}
else {
    Copy-Item .\claude\settings.json $settingsPath
}
```

**新建或合并 `C:\Users\<你的用户名>\.claude\settings.json` 后，必须编辑该文件**：

- `REPLACE_WITH_YOUR_DEEPSEEK_API_KEY` → 你自己的 DeepSeek API Key
- `C:/Users/<你的用户名>/.claude/statusline.ps1` → 把 `<你的用户名>` 替换为实际 Windows 用户名

如果原本已有可用的 `settings.json`，上面的脚本只会备份、不会覆盖；请手动把模板中 `env`、`theme`、`statusLine` 里需要的字段合并到原配置，并保留自己的真实令牌。

保存后重新打开 Claude Code。本机 Claude Code 版本为 `2.1.358`；`statusline.ps1` 已在 Windows PowerShell 5.1 中用样例 JSON 验证输出。

## 是否支持离线使用？

**当前配置不支持完全离线使用。**

| 部分 | 是否需要联网 |
|------|------------|
| 复制 `settings.json`、`statusline.ps1` | 不需要，配置文件本身可离线复制 |
| `statusline.ps1` 渲染状态栏 | 不需要；只读取 Claude Code 传入的本地 JSON，不访问网络 |
| Claude Code 的模型请求 | **需要联网**：当前 `ANTHROPIC_BASE_URL` 指向 `https://api.deepseek.com/anthropic`，需要能访问 DeepSeek API，并填写有效的 API Key |
| `g ai` 生成提交信息 | **需要联网**：依赖 Claude Code 的模型请求 |

安装 Claude Code 以及登录/配置模型服务也需要网络。离线时 Git 别名、WezTerm 和 PowerShell 提示符可以正常使用；但 Claude Code 的模型对话和 `g ai` 无法工作。

如果希望真正离线运行模型，需要把 `ANTHROPIC_BASE_URL` 换成可离线访问的本地 Anthropic 兼容服务并部署本地模型；本仓库不包含这样的本地模型服务。

## 公开范围

本目录只上传：

- `settings.json`：已脱敏的配置模板（不含真实令牌）；
- `statusline.ps1`：原样上传的本地状态栏脚本。

未上传以下本地运行数据：`C:\Users\<你的用户名>\.claude.json`（账号/项目状态），以及 `C:\Users\<你的用户名>\.claude\` 下的凭据文件、`projects\`、`sessions\`、`history.jsonl`、`shell-snapshots\`、`session-env\`、`file-history\`、`backups\` 和插件市场缓存。这些内容可能包含账号信息、命令历史或会话内容，不应提交到仓库。
