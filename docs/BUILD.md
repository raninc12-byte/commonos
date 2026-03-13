# Building the CommonOS ISO (Ubuntu LTS)

These scripts remaster an official Ubuntu Desktop ISO by extracting it, customizing the live filesystem, and repacking it.

## Requirements (build machine)

- Ubuntu (recommended): 22.04+ on a machine or VM with 30+ GB free disk.
- Tools:
  - `sudo apt-get update`
  - `sudo apt-get install -y xorriso squashfs-tools rsync wget p7zip-full`

## Build

1. Pick an Ubuntu LTS Desktop ISO URL (example: Ubuntu 24.04 Desktop).
2. Run:

```bash
./scripts/remaster-ubuntu.sh \
  --iso-url "https://releases.ubuntu.com/24.04/ubuntu-24.04-desktop-amd64.iso" \
  --workdir "$HOME/commonos-build" \
  --out "$HOME/CommonOS-ubuntu-lts-amd64.iso"
```

The output ISO is at the `--out` path.

## Try It

- VM: attach the ISO in VirtualBox/VMware/QEMU.
- USB: use a standard USB writer (Rufus, balenaEtcher, etc).

## Notes

- The customization is performed by `commonos/chroot-setup.sh` inside the extracted live filesystem.
- "Maintenance-Free Mode" is controlled by a systemd timer; you can toggle it via the "CommonOS Settings" app in the menu.

