
# >>> git-win-kit >>>
function g {
    if ($args[0] -eq 'ai') {
        $userProfile = [Environment]::GetFolderPath('UserProfile')
        & (Join-Path $userProfile 'git_ai_commit.ps1')
    }
    else {
        git @args
    }
}
$gitWinKitLocalBin = Join-Path ([Environment]::GetFolderPath('UserProfile')) '.local\bin'
if (($env:Path -split ';') -notcontains $gitWinKitLocalBin) { $env:Path = "$gitWinKitLocalBin;$env:Path" }
Remove-Variable gitWinKitLocalBin -ErrorAction SilentlyContinue
# <<< git-win-kit <<<

# >>> git-win-kit prompt >>>
function prompt {
    $previousSuccess = $?
    $esc = [char]27
    $boldGreen = "$esc[1;32m"
    $boldRed = "$esc[1;31m"
    $cyan = "$esc[36m"
    $boldBlue = "$esc[1;34m"
    $red = "$esc[31m"
    $yellow = "$esc[33m"
    $reset = "$esc[0m"
    $arrow = [char]0x279C
    $cross = [char]0x2717

    $savedLastExitCode = $LASTEXITCODE
    $currentPath = $ExecutionContext.SessionState.Path.CurrentLocation.Path
    $userProfile = [Environment]::GetFolderPath('UserProfile')
    if ($currentPath -ieq $userProfile) {
        $displayPath = '~'
    } else {
        $displayPath = Split-Path -Leaf $currentPath
        if (-not $displayPath) { $displayPath = $currentPath }
    }

    $gitBranch = $null
    $gitDirty = $false
    if (Get-Command git -ErrorAction SilentlyContinue) {
        $ErrorActionPreference = 'SilentlyContinue'
        $insideWorkTree = & git rev-parse --is-inside-work-tree 2>$null
        if ($LASTEXITCODE -eq 0 -and ($insideWorkTree | Select-Object -First 1) -eq 'true') {
            $branch = & git symbolic-ref --quiet --short HEAD 2>$null
            if ($LASTEXITCODE -eq 0 -and $branch) {
                $gitBranch = ($branch | Select-Object -First 1)
            } else {
                $commit = & git rev-parse --short HEAD 2>$null
                if ($LASTEXITCODE -eq 0 -and $commit) {
                    $gitBranch = ($commit | Select-Object -First 1).Trim()
                }
            }
            if ($gitBranch) {
                $changes = & git status --porcelain --ignore-submodules=dirty 2>$null
                $gitDirty = [bool]$changes
            }
        }
    }

    $global:LASTEXITCODE = $savedLastExitCode

    $arrowColor = if ($previousSuccess) { $boldGreen } else { $boldRed }
    $gitText = ''
    if ($gitBranch) {
        $gitText = " ${boldBlue}git:(${red}${gitBranch}${boldBlue})"
        if ($gitDirty) { $gitText += " ${yellow}${cross}" }
        $gitText += $reset
    }

    return "${arrowColor}${arrow}${reset} ${cyan}${displayPath}${reset}${gitText} "
}
# <<< git-win-kit prompt <<<
