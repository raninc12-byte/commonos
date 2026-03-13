# Downloading CommonOS From GitHub Releases

CommonOS releases publish the ISO split into parts so it can be hosted reliably on GitHub.

## Easiest (Windows)

Install GitHub CLI (`gh`), then run:

```powershell
.\scripts\get-commonos.ps1 -Repo "OWNER/REPO" -Tag "v0.1.0"
```

This downloads the release parts and produces `CommonOS.iso`.

## Easiest (macOS / Linux)

Install GitHub CLI (`gh`), then:

```bash
gh release download v0.1.0 -R OWNER/REPO -p "CommonOS-*.iso.part*"
cat CommonOS-*.iso.part* > CommonOS.iso
```

## Manual (No Tools): Linux / macOS

1. Download all files matching `CommonOS-*.iso.part*` from the Release assets.
2. Reassemble:

```bash
cat CommonOS-*.iso.part* > CommonOS.iso
```

3. Write `CommonOS.iso` to USB using your usual tool (Rufus, balenaEtcher, etc).

## Manual (No Tools): Windows

1. Download all files matching `CommonOS-*.iso.part*` from the Release assets.
2. Reassemble:

```bat
copy /b CommonOS-*.iso.part* CommonOS.iso
```

## Notes

- A `.sha256` is attached; verify it if you want extra confidence.
