# Downloading CommonOS From GitHub Releases

CommonOS releases publish the ISO split into parts so it can be hosted reliably on GitHub.

## Easiest (Windows)

Install GitHub CLI (`gh`), then run:

```powershell
.\scripts\get-commonos.ps1 -Repo "OWNER/REPO"
```

This downloads the latest release parts and produces `CommonOS.iso`.

To download a specific release tag instead:

```powershell
.\scripts\get-commonos.ps1 -Repo "OWNER/REPO" -Tag "v0.1.0"
```

## Easiest (macOS / Linux)

Install GitHub CLI (`gh`), then:

```bash
# (optional) see what tags/releases exist:
gh release list -R OWNER/REPO

# download the latest release:
gh release download -R OWNER/REPO -p "CommonOS-*.iso.part*"

# or download a specific tag:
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
- If you see `release not found`, the tag you requested doesn't exist in that repo or there is no published GitHub Release for it. Run `gh release list -R OWNER/REPO` and use one of the tags it shows.
- If you see `no assets to download`, the release exists but your `-p` pattern didn't match (or the release has no assets). List asset names with: `gh release view TAG -R OWNER/REPO --json assets --jq '.assets[].name'`.
