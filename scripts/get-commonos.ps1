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
    throw "Missing '$name'. Install it and re-run. (Required: gh; Optional: zstd, 7z)"
  }
}

Require-Cmd "gh"

$pattern = "CommonOS-*.iso.zst.part*"

Write-Host "Downloading $pattern from $Repo@$Tag ..."
gh release download $Tag -R $Repo -p $pattern

$parts = Get-ChildItem -File -Filter "CommonOS-*.iso.zst.part*" | Sort-Object Name
if ($parts.Count -eq 0) {
  throw "No parts found after download. Check Repo/Tag and try again."
}

$zst = ".\\CommonOS.iso.zst"
if (Test-Path $zst) { Remove-Item -Force $zst }

Write-Host "Reassembling to $zst ..."
$out = [System.IO.File]::OpenWrite((Resolve-Path -LiteralPath $zst))
try {
  foreach ($p in $parts) {
    $in = [System.IO.File]::OpenRead($p.FullName)
    try { $in.CopyTo($out) } finally { $in.Dispose() }
  }
} finally {
  $out.Dispose()
}

if (Get-Command "zstd" -ErrorAction SilentlyContinue) {
  Write-Host "Decompressing via zstd to $Output ..."
  zstd -d $zst -o $Output | Out-Null
  Write-Host "OK: $Output"
  exit 0
}

if (Get-Command "7z" -ErrorAction SilentlyContinue) {
  Write-Host "Decompressing via 7-Zip to current folder ..."
  # 7z writes output file next to input by default.
  7z x -y $zst | Out-Null
  if (Test-Path ".\\CommonOS.iso") {
    if ($Output -ne ".\\CommonOS.iso") {
      Move-Item -Force ".\\CommonOS.iso" $Output
    }
    Write-Host "OK: $Output"
    exit 0
  }
}

Write-Host "Downloaded and reassembled $zst."
Write-Host "Next: install either 'zstd' or '7-Zip' to extract it into an ISO."
exit 0

