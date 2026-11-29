#!/bin/bash
# Builds the Markev OS ARM64 live ISO. Runs inside a privileged debian:trixie
# container on a native ARM64 machine (see .github/workflows/build-iso.yml).
set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"
WORK="$REPO/work"
OUT="$REPO/out"

apt-get update
apt-get install -y --no-install-recommends \
  live-build debootstrap xorriso squashfs-tools mtools dosfstools \
  grub-efi-arm64-bin grub-common ca-certificates gnupg file

echo "live-build version: $(dpkg-query -W -f='${Version}' live-build)"

rm -rf "$WORK" "$OUT"
mkdir -p "$WORK" "$OUT"
cd "$WORK"

lb config \
  --distribution trixie \
  --architecture arm64 \
  --linux-flavours arm64 \
  --bootloaders grub-efi \
  --binary-images iso-hybrid \
  --archive-areas "main contrib non-free non-free-firmware" \
  --debian-installer none \
  --firmware-binary false \
  --firmware-chroot false \
  --chroot-squashfs-compression-type xz \
  --iso-application "Markev OS" \
  --iso-publisher "Hamed Al-Dahash" \
  --iso-volume "MARKEV_OS" \
  --image-name "markev-os" \
  --bootappend-live "boot=live components quiet splash console=tty0 plymouth.ignore-serial-consoles username=markev user-fullname=Markev hostname=markev-os locales=ar_KW.UTF-8 keyboard-layouts=us,ara keyboard-options=grp:alt_shift_toggle timezone=Asia/Kuwait"

# Our customisations (package lists, hooks, files)
cp -a "$REPO/live/." config/

# Drop any package name that does not exist in Debian 13 (printed in the log)
LIST=config/package-lists/markev.list.chroot
MISSING=""
for p in $(grep -vE '^\s*(#|$)' "$LIST"); do
  if ! apt-cache show "$p" >/dev/null 2>&1; then
    MISSING="$MISSING $p"
    sed -i "/^${p}\$/d" "$LIST"
  fi
done
echo "MARKEV-MISSING-PACKAGES:${MISSING:- none}"

# Branded GRUB menu
mkdir -p config/bootloaders
cp -a /usr/share/live/build/bootloaders/grub-pc config/bootloaders/
echo "--- default grub-pc bootloader template files:"
find config/bootloaders/grub-pc -type f | sort
if [ -f config/bootloaders/grub-pc/splash.png ]; then
  cp "$REPO/assets/grub-splash.png" config/bootloaders/grub-pc/splash.png
fi
find config/bootloaders/grub-pc -name '*.cfg' -exec sed -i \
  -e 's/Live system/Markev OS/g' \
  -e 's/Debian GNU\/Linux/Markev OS/g' {} +

lb build 2>&1 | tee "$OUT/build.log"

ISO="$(ls "$WORK"/*.iso | head -1)"
mv "$ISO" "$OUT/markev-os-arm64.iso"
cd "$OUT"
sha256sum markev-os-arm64.iso > markev-os-arm64.iso.sha256
ls -lh "$OUT"
