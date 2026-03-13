param(
  [Parameter(Mandatory = $true)]
  [string]$Repo,

  [string]$Tag = "",

  [string]$Pattern = "CommonOS-*.iso.part*",

  [string]$Output = ".\\CommonOS.iso"
)

$ErrorActionPreference = "Stop"

function Require-Cmd($name) {
  if (-not (Get-Command $name -ErrorAction SilentlyContinue)) {
    throw "Missing '$name'. Install it and re-run. (Required: gh)"
  }
}

Require-Cmd "gh"

if ([string]::IsNullOrWhiteSpace($Tag)) {
  Write-Host "No -Tag provided; using latest release for $Repo ..."
  try {
    $Tag = (gh release view -R $Repo --json tagName --jq .tagName 2>$null)
  } catch {
    $Tag = ""
  }
  if ([string]::IsNullOrWhiteSpace($Tag)) {
    throw "Could not determine latest release tag for $Repo. Try: gh release list -R $Repo"
  }
}

Write-Host "Downloading $Pattern from $Repo@$Tag ..."
try {
  gh release download $Tag -R $Repo -p $Pattern --clobber
} catch {
  Write-Host "Download failed."
  Write-Host "Common fixes:"
  Write-Host "- Check the repo slug: OWNER/REPO"
  Write-Host "- Check the tag exists and the release is published (example: v0.1.0)"
  Write-Host "- Run: gh auth login"
  Write-Host "- List assets for this release:"
  Write-Host "    gh release view $Tag -R $Repo --json assets --jq '.assets[].name'"
  try {
    $assets = (gh release view $Tag -R $Repo --json assets --jq ".assets[].name" 2>$null)
    if ($assets) {
      Write-Host "Assets found:"
      $assets | ForEach-Object { Write-Host "  - $_" }
      Write-Host "Tip: pass a different pattern via -Pattern (example: -Pattern \"*.iso*\" or -Pattern \"*.zst\")"
    }
  } catch {}
  throw
}

$parts =
  Get-ChildItem -File -Filter "CommonOS-*.iso.part*" |
  Sort-Object @(
    @{ Expression = {
      $m = [regex]::Match($_.Name, "\.part(\d+)")
      if ($m.Success) { [int]$m.Groups[1].Value } else { [int]::MaxValue }
    }},
    @{ Expression = "Name" }
  )
if ($parts.Count -eq 0) {
  throw "No parts found after download. Either the release has no split parts, or your -Pattern didn't match. List assets with: gh release view $Tag -R $Repo --json assets --jq '.assets[].name'"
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
