#!/usr/bin/env bash
# Called by Buildroot after the rootfs image is created.
# Assembles the final sdcard.img with A/B partition layout using genimage.
set -euo pipefail

BOARD_DIR="$(dirname "$(readlink -f "$0")")"
GENIMAGE_CFG="${BR2_EXTERNAL_VIBMON_PATH}/board/vibmon_rpi5/genimage.cfg"
GENIMAGE_TMP="${BUILD_DIR}/genimage.tmp"

# ── Boot VFAT image ─────────────────────────────────────────────────────────
# The rpi-firmware package copies kernel/dtb/overlays into TARGET_DIR/boot.
# Pack them into boot.vfat so genimage can embed the partition.
rm -rf "${GENIMAGE_TMP}"
mkdir -p "${GENIMAGE_TMP}"

genimage \
    --rootpath "${TARGET_DIR}" \
    --tmppath  "${GENIMAGE_TMP}" \
    --inputpath "${BINARIES_DIR}" \
    --outputpath "${BINARIES_DIR}" \
    --config "${GENIMAGE_CFG}"

echo "sdcard.img written to ${BINARIES_DIR}/sdcard.img"
echo "Flash: sudo dd if=\${BINARIES_DIR}/sdcard.img of=/dev/sdX bs=4M status=progress && sync"
