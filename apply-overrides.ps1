# Applies the DSH Claude-desktop overrides to a DSH profile.
# Idempotent: re-running on an already-patched profile changes nothing.
# Re-run after any DSH or dsh-claude-style update, since npm reinstalls overwrite node_modules.
#
# Usage:  powershell -ExecutionPolicy Bypass -File apply-overrides.ps1
#         powershell -ExecutionPolicy Bypass -File apply-overrides.ps1 -ProfileDir "D:\path\to\profiles\desktop"
#         add -DryRun to report without writing

param(
  [string]$ProfileDir = (Join-Path $env:USERPROFILE '.dsh\profiles\desktop'),
  [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
$utf8 = New-Object System.Text.UTF8Encoding $false
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'

function Backup-File([string]$path) {
  Copy-Item $path "$path.bak-$stamp"
}

function Write-File([string]$path, [string]$text) {
  if ($DryRun) { return }
  [System.IO.File]::WriteAllText($path, $text, $utf8)
}

# 1. Chat presentation defaults in the profile patch file.
$patch = Join-Path $ProfileDir 'cordis.patch.yml'
if (-not (Test-Path $patch)) { throw "Profile patch file not found: $patch" }
$text = [System.IO.File]::ReadAllText($patch)
if ($text -notmatch '(?m)^- id: ui-chat\s*$') { throw "No 'ui-chat' entry in $patch; add it by hand first." }
$nl = if ($text.Contains("`r`n")) { "`r`n" } else { "`n" }
$want = "    transcriptView: compact$nl    foldedReplies: all$nl    collapseTiming: completion$nl"
$pattern = '(?m)^    transcriptView: \w+\r?\n(    foldedReplies: \w+\r?\n)?(    collapseTiming: \w+\r?\n)?'
if ($text -match [regex]::Escape($want)) {
  Write-Host "[profile] ui-chat already set: skipped"
} elseif ($text -match $pattern) {
  Write-Host "[profile] ui-chat: setting transcriptView=compact, foldedReplies=all, collapseTiming=completion"
  if (-not $DryRun) { Backup-File $patch }
  Write-File $patch ([regex]::Replace($text, $pattern, [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $want }))
} else {
  throw "ui-chat block in $patch has no transcriptView line; edit it by hand."
}

# 2. Reasoning display default in the installed dsh-claude-style bundle.
$client = Join-Path $ProfileDir 'node_modules\dsh-claude-style\lib\client.js'
if (-not (Test-Path $client)) {
  Write-Host "[style] dsh-claude-style not installed at ${client}: skipped"
} else {
  $js = [System.IO.File]::ReadAllText($client)
  $old = 'reasoningDisplay:{type:"choice",values:Tm,default:Rn}'
  $new = 'reasoningDisplay:{type:"choice",values:Tm,default:Jl}'
  $count = ([regex]::Matches($js, [regex]::Escape($old))).Count
  if ($js.Contains($new) -and $count -eq 0) {
    Write-Host "[style] reasoning default already collapsed: skipped"
  } elseif ($count -eq 1) {
    Write-Host "[style] reasoning default: stepped -> collapsed"
    if (-not $DryRun) { Backup-File $client }
    Write-File $client $js.Replace($old, $new)
  } else {
    Write-Host "[style] pattern found $count times (dsh-claude-style version changed?): skipped, needs manual update"
  }
}

if ($DryRun) { Write-Host "Dry run: nothing written." } else { Write-Host "Done. Restart DSH Desktop." }
