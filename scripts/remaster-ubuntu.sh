#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  remaster-ubuntu.sh --iso-url URL --workdir DIR --out OUT_ISO

Remasters an Ubuntu Desktop ISO into a CommonOS ISO.

Notes:
  - Run on an Ubuntu machine.
  - Requires: xorriso, squashfs-tools, rsync, wget, p7zip-full
EOF
}

ISO_URL=""
WORKDIR=""
OUT_ISO=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --iso-url) ISO_URL="${2:-}"; shift 2 ;;
    --workdir) WORKDIR="${2:-}"; shift 2 ;;
    --out) OUT_ISO="${2:-}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown arg: $1" >&2; usage; exit 2 ;;
  esac
done

if [[ -z "$ISO_URL" || -z "$WORKDIR" || -z "$OUT_ISO" ]]; then
  echo "Missing required args." >&2
  usage
  exit 2
fi

need_cmd() { command -v "$1" >/dev/null 2>&1 || { echo "Missing dependency: $1" >&2; exit 1; }; }
need_cmd xorriso
need_cmd mksquashfs
need_cmd unsquashfs
need_cmd rsync
need_cmd wget
need_cmd 7z

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

mkdir -p "$WORKDIR"
ISO_PATH="$WORKDIR/base.iso"
EXTRACT_DIR="$WORKDIR/extract-cd"
EDIT_DIR="$WORKDIR/squashfs-root"

echo "[1/7] Download base ISO"
wget -O "$ISO_PATH" "$ISO_URL"

echo "[2/7] Extract ISO contents"
rm -rf "$EXTRACT_DIR"
mkdir -p "$EXTRACT_DIR"
7z x -o"$EXTRACT_DIR" "$ISO_PATH" >/dev/null

echo "[2.5/7] Apply CommonOS branding to ISO metadata (best-effort)"
if [[ -f "$EXTRACT_DIR/.disk/info" ]]; then
  echo "CommonOS (based on Ubuntu)" | sudo tee "$EXTRACT_DIR/.disk/info" >/dev/null
fi
if [[ -f "$EXTRACT_DIR/README.diskdefines" ]]; then
  sudo sed -i \
    -e 's/Ubuntu/CommonOS/g' \
    "$EXTRACT_DIR/README.diskdefines" || true
fi
if [[ -f "$EXTRACT_DIR/boot/grub/grub.cfg" ]]; then
  # Only touches user-facing menu strings; avoids changing IDs/paths.
  sudo sed -i \
    -e 's/Ubuntu/CommonOS/g' \
    "$EXTRACT_DIR/boot/grub/grub.cfg" || true
fi
if [[ -f "$EXTRACT_DIR/isolinux/txt.cfg" ]]; then
  sudo sed -i \
    -e 's/Ubuntu/CommonOS/g' \
    "$EXTRACT_DIR/isolinux/txt.cfg" || true
fi

echo "[3/7] Unsquashfs live filesystem"
rm -rf "$EDIT_DIR"
unsquashfs -d "$EDIT_DIR" "$EXTRACT_DIR/casper/filesystem.squashfs" >/dev/null

echo "[4/7] Customize live filesystem (chroot)"
sudo cp -a "$ROOT/commonos" "$EDIT_DIR/tmp/commonos"
sudo cp /etc/resolv.conf "$EDIT_DIR/etc/resolv.conf"
sudo mount --bind /dev "$EDIT_DIR/dev"
sudo mount --bind /proc "$EDIT_DIR/proc"
sudo mount --bind /sys "$EDIT_DIR/sys"
sudo chroot "$EDIT_DIR" /bin/bash -lc "/tmp/commonos/chroot-setup.sh"
sudo umount "$EDIT_DIR/dev" || true
sudo umount "$EDIT_DIR/proc" || true
sudo umount "$EDIT_DIR/sys" || true
sudo rm -rf "$EDIT_DIR/tmp/commonos"

echo "[5/7] Rebuild squashfs"
sudo rm -f "$EXTRACT_DIR/casper/filesystem.squashfs"
sudo mksquashfs "$EDIT_DIR" "$EXTRACT_DIR/casper/filesystem.squashfs" -noappend >/dev/null

echo "[6/7] Update filesystem size"
printf "%s" "$(sudo du -sx --block-size=1 "$EDIT_DIR" | cut -f1)" | sudo tee "$EXTRACT_DIR/casper/filesystem.size" >/dev/null

echo "[7/7] Repack ISO"
rm -f "$OUT_ISO"
(cd "$EXTRACT_DIR" && sudo find . -type f -print0 | sudo xargs -0 md5sum | sudo tee md5sum.txt >/dev/null)

# Replay the original ISO's boot config (more robust across Ubuntu releases).
sudo xorriso \
  -indev "$ISO_PATH" \
  -outdev "$OUT_ISO" \
  -map "$EXTRACT_DIR" / \
  -boot_image any replay \
  -volid "CommonOS" >/dev/null

echo "OK: $OUT_ISO"
