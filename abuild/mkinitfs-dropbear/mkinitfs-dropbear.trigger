#!/bin/sh
initscript=/usr/share/mkinitfs/initramfs-init
patchfile=/usr/share/mkinitfs/initramfs-init.hook.patch

if [ -f "$initscript" ] && ! grep -q "initramfs-init.func" "$initscript"; then
	echo "mkinitfs-dropbear: patching $initscript" >&2
	patch -p1 -d /usr/share/mkinitfs < "$patchfile"
else
	echo "mkinitfs-dropbear: $initscript not found or already patched, skipping" >&2
fi
