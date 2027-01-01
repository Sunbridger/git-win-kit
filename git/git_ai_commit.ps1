# ==========================================
#  Git AI Commit Assistant (V2.2 Windows PowerShell 版)
#  从 macOS bash 版移植,逻辑保持一致
#  兼容 PowerShell 5.1+ / PowerShell 7+
#  依赖: git、claude CLI (无需 bash / gum / n)
# ==========================================

# --- 0. 强制 UTF-8 无 BOM(修复中文在管道/控制台乱码) ---
# 注意: 必须用 UTF8Encoding($false),[Text.Encoding]::UTF8 会在管道开头写入 BOM 污染 prompt
$utf8NoBom = [System.Text.UTF8Encoding]::new($false)
[Console]::OutputEncoding = $utf8NoBom
$OutputEncoding = $utf8NoBom

# 注意: 所有输出被捕获的 git 命令都带 -c color.ui=false,
# 防止用户 gitconfig 里 color.ui=always 的 ANSI 色码混入 diff 污染 AI 输入

# --- 1. 环境检查 ---
if (-not (Get-Command claude -ErrorAction SilentlyContinue)) {
    Write-Host "❌ 错误: 未找到 claude CLI,请先安装:" -ForegroundColor Red
    Write-Host "   irm https://claude.ai/install.ps1 | iex" -ForegroundColor Yellow
    exit 1
}

git rev-parse --is-inside-work-tree *> $null
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ 错误: 当前目录不是 git 仓库" -ForegroundColor Red
    exit 1
}

# --- 2. 获取变动内容(排除干扰文件) ---
$ExcludeArgs = @('--', '.',
    ':(exclude)package-lock.json', ':(exclude)pnpm-lock.yaml',
    ':(exclude)*.pdf', ':(exclude)dist/*', ':(exclude).next/*')

$changes = git -c color.ui=false status --porcelain @ExcludeArgs
if (-not $changes) {
    Write-Host "⚠️  没有检测到代码变动 (No changes to commit)." -ForegroundColor Yellow
    exit 0
}

# 判断 HEAD 是否存在(全新空仓库场景)
git rev-parse --verify HEAD *> $null
$hasHead = ($LASTEXITCODE -eq 0)

function Get-StatDiff {
    if ($hasHead) {
        (git -c color.ui=false diff --stat HEAD @ExcludeArgs) -join "`n"
    } else {
        (git -c color.ui=false diff --stat --cached @ExcludeArgs) -join "`n"
    }
}

# 生成 diff 用于 AI 分析(包含未跟踪文件的内容)
if ($hasHead) {
    $diff = (git -c color.ui=false diff HEAD @ExcludeArgs) -join "`n"
} else {
    $diff = (git -c color.ui=false diff --cached @ExcludeArgs) -join "`n"
    if (-not $diff) { $diff = (git -c color.ui=false diff @ExcludeArgs) -join "`n" }
}

# 补充未跟踪文件的内容(两个分支通用;修复 bash 版空仓库时遗漏的问题)
$untracked = git -c color.ui=false ls-files --others --exclude-standard @ExcludeArgs
if ($untracked) {
    foreach ($file in @($untracked)) {
        $content = Get-Content -LiteralPath $file -Encoding UTF8 -ErrorAction SilentlyContinue
        if ($null -eq $content) { $content = @() }
        $plusLines = (@($content) | ForEach-Object { "+$_" }) -join "`n"
        $diff += "`ndiff --git a/$file b/$file`nnew file mode 100644`n$plusLines"
    }
}

# --- 3. 长度检查与自动降级逻辑 ---
$lineCount = @(($diff -split "`n") | Where-Object { $_ -ne '' }).Count
$mode = "FULL_DIFF"

if ($lineCount -gt 2000) {
    Write-Host "🚨 Diff 规模巨大 ($lineCount 行)!" -ForegroundColor Red
    Write-Host "已自动切换为 [简易模式] (仅分析变更文件列表)。" -ForegroundColor Gray
    $diff = Get-StatDiff
    $mode = "STAT_ONLY"
} elseif ($lineCount -gt 800) {
    Write-Host ""
    Write-Host "🔍 检测到较多改动 ($lineCount 行),请选择方式:" -ForegroundColor Yellow
    Write-Host "  [1] 直接分析 (Full Diff)"
    Write-Host "  [2] 仅分析文件名 (Stat Only)"
    Write-Host "  [3] 手动提交 (Abort)"
    $choice = Read-Host "输入 1/2/3 [默认 1]"
    if ($choice -eq '2') {
        $diff = Get-StatDiff
        $mode = "STAT_ONLY"
    } elseif ($choice -eq '3') {
        Write-Host "❌ 已取消,请手动提交。" -ForegroundColor Red
        exit 0
    }
}

# --- 4. 定义 Prompt ---
# 用占位符替换而非直接插值,防止 diff 内容中的行首引号+@ 组合提前终止 here-string
$promptTemplate = @"
你是代码审查助手。请分析以下变更(模式: __MODE__),输出两段内容:

【分析】(1-3 行,每行一点技术要点,不要复述代码)

【Commit】最后一行必须是符合 Conventional Commits 的中文提交信息,格式: type: 描述
- type 只允许: feat | fix | docs | style | refactor | perf | test | chore
- 纯中文,无 Markdown,无引号,无前缀词

变更内容:
__DIFF__
"@
$prompt = $promptTemplate.Replace('__MODE__', $mode).Replace('__DIFF__', $diff)

# --- 5. 执行 Claude 分析(stdin 管道传递,规避 Windows 命令行长度限制) ---
Write-Host ""
Write-Host "🤖 Claude 思考中,请稍候..." -ForegroundColor Cyan
$output = $prompt | claude -p
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ claude 调用失败 (退出码 $LASTEXITCODE)" -ForegroundColor Red
    exit 1
}

# --- 6. 提取与展示结果 ---
# 取最后一行匹配 Conventional Commits 格式的内容作为 MSG
$msgPattern = '^\s*(feat|fix|docs|style|refactor|perf|test|chore|build|ci|revert)(\(.+\))?\s*:'
$msgLine = $null
foreach ($line in @($output)) {
    if ($line -match $msgPattern) { $msgLine = $line }
}

if ($msgLine) {
    $analysis = (@($output) | Where-Object { $_ -ne $msgLine }) -join "`n"
} else {
    $analysis = @($output) -join "`n"
}

Write-Host ""
if ($analysis) {
    Write-Host $analysis
}
Write-Host ""

# --- 7. 交互式确认 ---
$defaultMsg = if ($msgLine) { $msgLine.Trim() } else { '' }
Write-Host "⬇️  请确认或修改提交信息 ⬇️" -ForegroundColor Magenta
$finalMsg = Read-Host "Commit Message [Enter=使用默认: $defaultMsg]"

if ([string]::IsNullOrWhiteSpace($finalMsg)) { $finalMsg = $defaultMsg }

if ([string]::IsNullOrWhiteSpace($finalMsg)) {
    Write-Host ""
    Write-Host "❌ 提交已取消(没有可用的提交信息)" -ForegroundColor Red
    exit 0
}

# --- 8. 执行 Git 操作(Enter 默认确认,与 Mac 版 gum confirm 一致) ---
$confirm = Read-Host "确定执行 git add . 并提交 `"$finalMsg`" 吗? (Y/n)"
if ($confirm -notmatch '^[nN]') {
    Write-Host "📦 执行 git add ." -ForegroundColor Green
    git add .
    Write-Host "🚀 执行 git commit" -ForegroundColor Green
    git commit --no-verify -m $finalMsg
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✨ 提交成功!" -ForegroundColor Green
    } else {
        Write-Host "❌ commit 失败" -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "❌ 操作已取消" -ForegroundColor Red
    Write-Host "📝 建议草案: $finalMsg" -ForegroundColor Gray
    exit 0
}
