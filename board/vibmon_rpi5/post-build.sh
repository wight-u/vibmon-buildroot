#!/usr/bin/env bash
# Called by Buildroot after all packages are installed into TARGET_DIR,
# before the filesystem image is created.
set -euo pipefail

TARGET_DIR="$1"
BR2_EXTERNAL_VIBMON="${BR2_EXTERNAL_VIBMON_PATH:-$(dirname "$(readlink -f "$0")")/../..}"

# ── /data directory skeleton ────────────────────────────────────────────────
# The data ext4 partition is mounted at /data at runtime.  Create the mount
# point and the subdirectories that the gateway writes to, with correct
# ownership for the vibmon user (uid/gid resolved at build time via
# BR2_ROOTFS_USERS_TABLES — Buildroot has already created the user by now).

mkdir -p "${TARGET_DIR}/data/vibmon"
chmod 0750 "${TARGET_DIR}/data" "${TARGET_DIR}/data/vibmon"
# Ownership (vibmon:vibmon) is applied by Buildroot's fakeroot layer via
# BR2_ROOTFS_USERS_TABLES; we cannot chown here as we run as a normal user.

# ── /var/lib/vibmon → /data/vibmon symlink ──────────────────────────────────
# systemd's StateDirectory=vibmon resolves to /var/lib/vibmon.  Redirect it
# to the writable data partition so the read-only rootfs is not violated.
mkdir -p "${TARGET_DIR}/var/lib"
ln -sfn /data/vibmon "${TARGET_DIR}/var/lib/vibmon"

# ── systemd: enable vibmon-gateway.service ──────────────────────────────────
WANTS_DIR="${TARGET_DIR}/usr/lib/systemd/system/multi-user.target.wants"
mkdir -p "${WANTS_DIR}"
ln -sf ../vibmon-gateway.service "${WANTS_DIR}/vibmon-gateway.service"

# ── systemd: enable sshd.service and networking ─────────────────────────────
ln -sf ../sshd.service "${WANTS_DIR}/sshd.service"
ln -sf ../sshd-keygen.service "${WANTS_DIR}/sshd-keygen.service"
ln -sf ../systemd-networkd.service "${WANTS_DIR}/systemd-networkd.service"
ln -sf ../systemd-resolved.service "${WANTS_DIR}/systemd-resolved.service"

# ── SSH authorized_keys injection ────────────────────────────────────────────
# Keys are never committed to the repo. Two sources, env var wins over overlay:
#   1. VIBMON_SSH_PUBKEY env var — set by CI or: export VIBMON_SSH_PUBKEY=$(cat ~/.ssh/id_ed25519.pub)
#   2. board/vibmon_rpi5/rootfs-overlay-local/root/.ssh/authorized_keys (gitignored)
#      — populated once: mkdir -p .../rootfs-overlay-local/root/.ssh && cp ~/.ssh/id_ed25519.pub .../authorized_keys
# Buildroot merges rootfs-overlay-local into TARGET_DIR before this script runs,
# so source 2 is already at the destination path when we get here.
AUTHORIZED_KEYS_DST="${TARGET_DIR}/root/.ssh/authorized_keys"
if [ -n "${VIBMON_SSH_PUBKEY:-}" ]; then
    install -d -m 0700 "${TARGET_DIR}/root/.ssh"
    printf '%s\n' "${VIBMON_SSH_PUBKEY}" > "${AUTHORIZED_KEYS_DST}"
    chmod 0600 "${AUTHORIZED_KEYS_DST}"
    echo "vibmon: SSH authorized_keys written from VIBMON_SSH_PUBKEY"
elif [ -f "${AUTHORIZED_KEYS_DST}" ]; then
    # File placed by rootfs-overlay-local — just enforce permissions.
    chmod 0700 "${TARGET_DIR}/root/.ssh"
    chmod 0600 "${AUTHORIZED_KEYS_DST}"
    echo "vibmon: SSH authorized_keys present from rootfs-overlay-local"
else
    echo "WARNING: no SSH public key configured — SSH login will not work on this image." >&2
    echo "  Option A (one-time): copy your pubkey to board/vibmon_rpi5/rootfs-overlay-local/root/.ssh/authorized_keys" >&2
    echo "  Option B (CI/shell): export VIBMON_SSH_PUBKEY=\$(cat ~/.ssh/id_ed25519.pub)" >&2
fi

# cmdline.txt is installed to images/rpi-firmware/ by BR2_PACKAGE_RPI_FIRMWARE_CMDLINE_FILE
