#!/usr/bin/env bash
set -euo pipefail

# Build script for N210 Hybrid OS (Debian 13 "trixie", amd64, hybrid ISO).
# Requires a Debian/Ubuntu host with:
#   sudo apt-get install -y live-build debootstrap debian-archive-keyring \
#     syslinux-common isolinux grub-efi-amd64-bin grub-pc-bin mtools dosfstools \
#     xorriso squashfs-tools zstd ca-certificates

if [[ "${EUID}" -ne 0 ]]; then
    echo "Error: run with root privileges (sudo ./build.sh)." >&2
    exit 1
fi

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "${SCRIPT_DIR}"

for tool in lb xorriso mksquashfs; do
    if ! command -v "${tool}" >/dev/null 2>&1; then
        echo "Error: missing required tool '${tool}'. Install live-build, xorriso, squashfs-tools, and zstd." >&2
        exit 1
    fi
done

lb clean --binary || true

lb config noauto \
    --architecture amd64 \
    --distribution trixie \
    --archive-areas "main contrib non-free non-free-firmware" \
    --debian-installer false \
    -b iso-hybrid \
    --bootloaders "syslinux,grub-efi" \
    --chroot-squashfs-compression-type zstd \
    --chroot-filesystem squashfs \
    --apt-recommends false \
    --apt-indices false \
    --cache true \
    --iso-application "N210 Hybrid OS" \
    --iso-volume "N210_HYBRID_13" \
    --bootappend-live "boot=live components quiet"

# Ensure executable permissions on hook, helper script, and session autostart
chmod 0755 config/hooks/normal/0100-n210-tune.hook.chroot
chmod 0755 config/includes.chroot/usr/local/sbin/n210-modules
chmod 0755 config/includes.chroot/etc/skel/.config/openbox/autostart

lb build 2>&1 | tee build.log

ISO="$(ls -1 live-image-*.hybrid.iso *.hybrid.iso 2>/dev/null | head -n 1 || true)"
OUT_ISO="n210-hybrid-os-13-amd64.hybrid.iso"
if [[ -n "${ISO}" ]]; then
    if [[ "${ISO}" != "${OUT_ISO}" ]]; then
        mv -f "${ISO}" "${OUT_ISO}"
    fi
    sha256sum "${OUT_ISO}" | tee "${OUT_ISO}.sha256"
    ls -lh "${OUT_ISO}"
    echo "[OK] Built ISO: ${SCRIPT_DIR}/${OUT_ISO}"
else
    echo "Error: lb build finished without producing a *.hybrid.iso file. Check build.log." >&2
    exit 1
fi
