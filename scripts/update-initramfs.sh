#!/bin/sh
set -e -u
. /etc/lbu/lbu.conf

# Settings
MEDIA=/media/$LBU_MEDIA
BOOT=$MEDIA/boot
MODLOOP=$BOOT/modloop-lts
INITRAMFS=$BOOT/initramfs-lts
MKINITFSCONF=/etc/mkinitfs/mkinitfs.conf

# Cleanup
cleanup() {
    echo Cleaning up...
    rm -f "$INITRAMFS.new"
    umount /.modloop 2>/dev/null || true
    mount -o remount,ro "$MEDIA" 2>/dev/null || true
}

# Mount modloop
mount -o loop,ro "$MODLOOP" /.modloop
echo "Modloop mounted to: /.modloop"

# Trap exit so we always clean up
trap cleanup EXIT

# Extract KVER
KVER=$(basename /.modloop/modules/*-lts)
echo "Kernel version: $KVER"

# Build initramfs
mount -o remount,rw "$MEDIA"
mkinitfs -c "$MKINITFSCONF" -b / -o "$INITRAMFS.new" "$KVER"
mv "$INITRAMFS.new" "$INITRAMFS"
echo "Initramfs built: $INITRAMFS"
