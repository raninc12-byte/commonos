# Downloading CommonOS From GitHub Releases

CommonOS releases publish the ISO as a compressed file split into parts so it can be hosted reliably on GitHub.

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

## Notes

- A `.sha256` is attached for the compressed file; verify it if you want extra confidence.

