# Claude Code status line - context usage display
# Zero dependencies: Windows PowerShell 5.1+ (no jq / python / node needed)
# Claude Code pipes a JSON payload to stdin; whatever we print to stdout is shown.

$ErrorActionPreference = 'SilentlyContinue'

# --- read stdin as UTF-8 bytes ---
$stdin = [Console]::OpenStandardInput()
$ms = New-Object System.IO.MemoryStream
$stdin.CopyTo($ms)
$json = ([System.Text.Encoding]::UTF8.GetString($ms.ToArray())).Trim([char[]]@([char]0xFEFF)).Trim()
if ([string]::IsNullOrWhiteSpace($json)) { exit 0 }
try { $d = $json | ConvertFrom-Json } catch { exit 0 }

# --- model display name ---
$model = 'model'
if ($d.model -and $d.model.display_name) { $model = [string]$d.model.display_name }

# --- current directory basename ---
$cwd = ''
if ($d.workspace -and $d.workspace.current_dir) { $cwd = [string]$d.workspace.current_dir }
elseif ($d.cwd) { $cwd = [string]$d.cwd }
$dir = ''
if ($cwd) {
    $trimmed = $cwd.TrimEnd([char[]]@('\', '/'))
    $dir = [System.IO.Path]::GetFileName($trimmed)
    if ([string]::IsNullOrEmpty($dir)) { $dir = $cwd }
}

# --- context window usage ---
$hasWin = $false
$winSize = 0.0
$tok = 0.0
$pct = $null
$cw = $d.context_window
if ($cw) {
    if ($cw.context_window_size) {
        $winSize = [double]$cw.context_window_size
        $hasWin = ($winSize -gt 0)
    }
    if ($null -ne $cw.total_input_tokens) { $tok = [double]$cw.total_input_tokens }
    if ($null -ne $cw.used_percentage) { $pct = [double]$cw.used_percentage }
    if ($tok -le 0 -and $cw.current_usage) {
        $u = $cw.current_usage
        $tok = [double]$u.input_tokens + [double]$u.cache_creation_input_tokens + [double]$u.cache_read_input_tokens
    }
}
if ($null -eq $pct) {
    if ($hasWin) { $pct = 100.0 * $tok / $winSize } else { $pct = 0.0 }
}

# used_percentage is relative to the auto-compact window (>= v2.1.336)
$clamped = [Math]::Min(100.0, [Math]::Max(0.0, $pct))
$pInt = [int][Math]::Floor($clamped + 0.5)
$filled = [int][Math]::Floor($clamped / 10.0 + 0.5)
$bar = ('#' * $filled) + ('-' * (10 - $filled))

# --- compose the line ---
$line = '{0} | {1} | ctx {2}% [{3}]' -f $model, $dir, $pInt, $bar
if ($hasWin) {
    $tokK = [int][Math]::Floor($tok / 1000.0 + 0.5)
    $winK = [int][Math]::Floor($winSize / 1000.0 + 0.5)
    $fullPct = [int][Math]::Floor((100.0 * $tok / $winSize) + 0.5)
    $line += (' | {0}k/{1}k ({2}%)' -f $tokK, $winK, $fullPct)
} elseif ($tok -gt 0) {
    $tokK = [int][Math]::Floor($tok / 1000.0 + 0.5)
    $line += (' | {0}k tok' -f $tokK)
}

# --- write UTF-8 to stdout ---
$bytes = [System.Text.Encoding]::UTF8.GetBytes($line + "`n")
$out = [Console]::OpenStandardOutput()
$out.Write($bytes, 0, $bytes.Length)
$out.Flush()
exit 0
