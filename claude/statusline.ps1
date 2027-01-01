# Claude Code status line - styled context usage (ANSI colors)
# Zero dependencies: Windows PowerShell 5.1+
# Shows usage relative to the model's full context window, e.g. 118k/1049k (11%).
# Pure ASCII file: the separator glyph is built from a [char] code so PS 5.1
# never misreads the script encoding.

$ErrorActionPreference = 'SilentlyContinue'

# --- read stdin as UTF-8 bytes ---
$stdin = [Console]::OpenStandardInput()
$ms = New-Object System.IO.MemoryStream
$stdin.CopyTo($ms)
$json = ([System.Text.Encoding]::UTF8.GetString($ms.ToArray())).Trim([char[]]@([char]0xFEFF)).Trim()
if ([string]::IsNullOrWhiteSpace($json)) { exit 0 }
try { $d = $json | ConvertFrom-Json } catch { exit 0 }

# --- ANSI helpers ---
$esc = [string][char]27
function Paint([string]$code, [string]$text) {
    return ($esc + '[' + $code + 'm' + $text + $esc + '[0m')
}
$sep = [string][char]0x2502   # vertical bar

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
$cw = $d.context_window
if ($cw) {
    if ($cw.context_window_size) {
        $winSize = [double]$cw.context_window_size
        $hasWin = ($winSize -gt 0)
    }
    if ($null -ne $cw.total_input_tokens) { $tok = [double]$cw.total_input_tokens }
    if ($tok -le 0 -and $cw.current_usage) {
        $u = $cw.current_usage
        $tok = [double]$u.input_tokens + [double]$u.cache_creation_input_tokens + [double]$u.cache_read_input_tokens
    }
}

# --- compose segments ---
# model: bold cyan | dir: bold blue
# usage (tokens + percent of full window): green < 50%, bold yellow 50-74%, bold red >= 75%
$parts = @()
$parts += (Paint '1;36' $model)
if ($dir) { $parts += (Paint '1;34' $dir) }

if ($hasWin) {
    $tokK = [int][Math]::Floor($tok / 1000.0 + 0.5)
    $winK = [int][Math]::Floor($winSize / 1000.0 + 0.5)
    $fullPct = [int][Math]::Floor((100.0 * $tok / $winSize) + 0.5)
    $pctClamped = [Math]::Min(100, [Math]::Max(0, $fullPct))
    $pctCode = '1;32'
    if ($pctClamped -ge 75) { $pctCode = '1;31' }
    elseif ($pctClamped -ge 50) { $pctCode = '1;33' }
    $usagePart = Paint $pctCode ("{0}k/{1}k ({2}%)" -f $tokK, $winK, $fullPct)
    $parts += $usagePart
} elseif ($tok -gt 0) {
    $tokK = [int][Math]::Floor($tok / 1000.0 + 0.5)
    $parts += (Paint '32' ("{0}k tok" -f $tokK))
}

$sepText = ' ' + (Paint '90' $sep) + ' '
$line = $parts -join $sepText

# --- write UTF-8 to stdout ---
$bytes = [System.Text.Encoding]::UTF8.GetBytes($line + "`n")
$out = [Console]::OpenStandardOutput()
$out.Write($bytes, 0, $bytes.Length)
$out.Flush()
exit 0
