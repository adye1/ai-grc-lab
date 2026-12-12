# Blocks commits that look like they hold secrets. A backstop, not a guarantee.
param([switch]$Staged, [string]$Path)
$root = if ($Path) { (Resolve-Path $Path).Path } else { Split-Path $PSScriptRoot }
$rules = [ordered]@{
  'private key'        = '-----BEGIN [A-Z ]*PRIVATE KEY-----'
  'AWS access key'     = 'AKIA[0-9A-Z]{16}'
  'GitHub token'       = 'gh[pousr]_[A-Za-z0-9]{36,}|github_pat_[A-Za-z0-9_]{40,}'
  'API key (sk-)'      = '\bsk-[A-Za-z0-9_-]{24,}'
  'JSON web token'     = 'eyJ[A-Za-z0-9_-]{10,}\.eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}'
  'quoted credential'  = '(?i)(password|passwd|pwd|secret|token|api[_-]?key)["'']?\s*[:=]\s*["''][^"''$<{]{6,}["'']'
  'env-file credential' = '(?im)^\s*(export\s+)?[A-Z0-9_]*(PASSWORD|SECRET|TOKEN|API_?KEY)\s*=\s*[^\s"''$<{]{6,}'
}
# Optional per-repo list of words that must never be published, one regex per line.
$deny = Join-Path $root '.publish-denylist'
if (Test-Path $deny) { Get-Content $deny | Where-Object { $_ -and $_ -notmatch '^#' } | ForEach-Object { $rules["denylisted: $_"] = "(?i)$_" } }
$skip = 'tools/check-secrets.ps1', '.publish-denylist'

if ($Staged) {
  $files = @(git -C $root diff --cached --name-only --diff-filter=ACMR)
  if ($LASTEXITCODE -ne 0) { Write-Host 'Could not list staged files.'; exit 1 }
} else {
  $files = @(Get-ChildItem -LiteralPath $root -Recurse -File -Force | ForEach-Object { $_.FullName.Substring($root.Length + 1).Replace('\', '/') } | Where-Object { $_ -notmatch '^(\.git|public|resources)/' })
}
# Office files are zip archives: read the text of every XML part, properties included.
function Get-OfficeText($f) {
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  $tmp = $null
  if ($Staged) {
    $tmp = (git -C $root checkout-index --temp -- $f).Split("`t")[0]
    $file = Join-Path $root $tmp
  } else { $file = Join-Path $root $f }
  try {
    $zip = [IO.Compression.ZipFile]::OpenRead($file)
    try {
      $all = foreach ($e in $zip.Entries | Where-Object { $_.FullName -match '\.(xml|rels)$' }) {
        $r = New-Object IO.StreamReader($e.Open())
        $x = $r.ReadToEnd(); $r.Close()
        ($x -replace '</(w:p|a:p|si)>', "`n" -replace '<[^>]+>', '')
        [regex]::Matches($x, 'Target="([^"]+)"') | ForEach-Object { $_.Groups[1].Value }
      }
    } finally { $zip.Dispose() }
    $all -join "`n"
  } finally { if ($tmp) { Remove-Item -LiteralPath (Join-Path $root $tmp) -Force } }
}
$hits = @()
foreach ($f in $files) {
  if ($skip -contains $f) { continue }
  if ($f -match '(?i)(^|/)\.env($|\.)|\.(pfx|p12|key|pem|kdbx)$') { $hits += "$f : file type that usually holds secrets"; continue }
  if ($f -match '(?i)\.(docx|xlsx|pptx)$') { $text = Get-OfficeText $f }
  else { $text = if ($Staged) { (git -C $root show ":$f") -join "`n" } else { Get-Content -LiteralPath (Join-Path $root $f) -Raw } }
  if (-not $text) { continue }
  foreach ($r in $rules.GetEnumerator()) { if ($text -match $r.Value) { $hits += "$f : $($r.Key)" } }
}
if ($hits) { Write-Host 'BLOCKED - check these before committing:'; $hits | ForEach-Object { Write-Host "  $_" }; exit 1 }
Write-Host "Secret check passed ($($files.Count) files)."
exit 0
