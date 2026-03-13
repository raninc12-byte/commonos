# Downloading CommonOS From GitHub Releases

CommonOS releases publish the ISO as a compressed file split into parts so it can be hosted reliably on GitHub.

## Easiest (Recommended): GitHub CLI

This avoids clicking a bunch of assets one-by-one.

### Windows (PowerShell)

1. Install GitHub CLI (`gh`) from the official installer.
2. Run from the repo root:

```powershell
.\scripts\get-commonos.ps1 -Repo "OWNER/REPO" -Tag "v0.1.0"
```

It downloads the right files from the release, reassembles them, and produces `CommonOS.iso` in the current folder.

### macOS / Linux (bash)

1. Install GitHub CLI (`gh`) and `zstd`.
2. Download parts from a tag:

```bash
gh release download v0.1.0 -R OWNER/REPO -p "CommonOS-*.iso.zst.part*"
cat CommonOS-*.iso.zst.part* > CommonOS.iso.zst
zstd -d CommonOS.iso.zst -o CommonOS.iso
```

## Manual (No Tools)

Use this if you don’t want to install `gh`.

## Steps (Linux / macOS)

1. Download all files matching `CommonOS-*.iso.zst.part*` from the Release assets.
2. Reassemble:

```bash
cat CommonOS-*.iso.zst.part* > CommonOS.iso.zst
```

3. Decompress:

```bash
zstd -d CommonOS.iso.zst -o CommonOS.iso
```

4. Write to USB using your usual tool (Rufus, balenaEtcher, etc).

## Steps (Windows)

1. Download all `CommonOS-*.iso.zst.part*` files from the Release assets into the same folder.
2. Reassemble:

```bat
copy /b CommonOS-*.iso.zst.part* CommonOS.iso.zst
```

3. Decompress:

- Easiest: use 7-Zip to extract `CommonOS.iso.zst` into `CommonOS.iso`.
- Or install `zstd` and run:

```powershell
zstd -d .\CommonOS.iso.zst -o .\CommonOS.iso
```

## Notes

- A `.sha256` is attached for the compressed file; verify it if you want extra confidence.
