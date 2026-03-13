param(
  [Parameter(Mandatory = $true)]
  [string]$Repo,

  [Parameter(Mandatory = $true)]
  [string]$Tag,

  [string]$Output = ".\\CommonOS.iso"
)

$ErrorActionPreference = "Stop"

function Require-Cmd($name) {
  if (-not (Get-Command $name -ErrorAction SilentlyContinue)) {
    throw "Missing '$name'. Install it and re-run. (Required: gh)"
  }
}

Require-Cmd "gh"

$pattern = "CommonOS-*.iso.part*"

Write-Host "Downloading $pattern from $Repo@$Tag ..."
try {
  gh release download $Tag -R $Repo -p $pattern --clobber
} catch {
  Write-Host "Download failed."
  Write-Host "Common fixes:"
  Write-Host "- Check the repo slug: OWNER/REPO"
  Write-Host "- Check the tag exists and the release is published (example: v0.1.0)"
  Write-Host "- Run: gh auth login"
  throw
}

$parts = Get-ChildItem -File -Filter "CommonOS-*.iso.part*" | Sort-Object Name
if ($parts.Count -eq 0) {
  throw "No parts found after download. Check Repo/Tag and try again."
}

if (Test-Path $Output) { Remove-Item -Force $Output }

Write-Host "Reassembling to $Output ..."
$out = [System.IO.File]::OpenWrite((Resolve-Path -LiteralPath $Output))
try {
  foreach ($p in $parts) {
    $in = [System.IO.File]::OpenRead($p.FullName)
    try { $in.CopyTo($out) } finally { $in.Dispose() }
  }
} finally {
  $out.Dispose()
}

Write-Host "OK: $Output"
