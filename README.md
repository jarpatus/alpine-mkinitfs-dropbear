# Alpine Linux (diskless) initramfs dropbear support
Adds SSH (dropbear) support to Alpine Linux's initramfs. To be used in a diskless installation to decrypt an encrypted
apkovl archive on boot via SSH.

# Use cases
You can run a diskless Alpine Linux installation with what is almost like full disk encryption, as your apkovl files are encrypted.
You can then also fully encrypt all remaining drives using the technology of your choice and decrypt them from /etc/fstab,
/etc/local.d, or similar.

# Installation

You need to build .apk for yourself. Sorry I do not have enough free time to go thru official process to get this official repo. So.

Pre-requisites for building .apk packages:

```
sudo apk add alpine-sdk
abuild-keygen -a
```

Build .apk package:

```
cd abuild/mkinitfs-dropbear
abuild checksum
abuild -r
```

Install:

```
sudo apk add ~/packages/abuild/*/mkinitfs-dropbear-*.apk
```

# Configuration

## mkinitfs
Add "dropbear" to /etc/mkinitfs/mkinitfs.conf (example: /etc/mkinitfs/mkinitfs.conf.dropbear).

## dropbear
Generate Dropbear host keys: ```dropbearkey -t ed25519 -f /etc/mkinitfs/dropbear/dropbear_host_key```. An example host key is included, but for good
practice generate a new one regardless.

Only public key authentication is supported. Generate a client SSH key and add the public key to /etc/mkinitfs/dropbear/authorized_keys.

## lbu
Modify ```/etc/lbu/lbu.conf```, uncomment ```ENCRYPTION=$DEFAULT_CIPHER```, and optionally add ```PASSWORD=xxx``` to generate encrypted
apkovl archives. Don't forget to ```lbu commit```.

# Kernel updates
Stock `update-kernel` and `mkinitfs` have no diskless awareness and no version check - every run unconditionally
rebuilds the initramfs into a scratch dir and overwrites whatever is on boot media, even if nothing changed.
`usr/sbin/mkinitfs-dropbear` and `usr/sbin/update-kernel-dropbear` (installed by this package) work around that:

* `mkinitfs-dropbear` mounts `/boot/modloop-$FLAVOR` itself, detects the kernel version from it, and builds the
  initramfs directly from `/`, writing it to `/boot/initramfs-$FLAVOR` only after a successful build.
* `update-kernel-dropbear` compares the latest `linux-lts` version available in your repositories against a local
  marker file (`/boot/.linux-lts.version`). If nothing changed it exits immediately. If there is a new kernel, it
  runs stock `update-kernel` (to fetch the new kernel/modloop), then calls `mkinitfs-dropbear` to rebuild the
  initramfs correctly, and updates the marker file.

Run it from cron with `-q` to keep it silent unless a kernel was actually updated:

```
0 3 * * * update-kernel-dropbear -q
```

# Recovery
We DO modify how the apkovl is unpacked including how password is read from console. In case of bugs or other problems, you may find yourself
locked out. Always have a recovery method available - grub menu entry with an old kernel and/or initramfs, bootable USB, etc. 
It is possible to build initramfs without dropbear support or other customizations related just by removing "dropbear" from mkinitfs.conf.

Please DO NOT compile and install .apk unless you know how to recover in case of non-bootable server.

# Problems
* If the ip=xxx kernel option is added, the init script won't work with the local package cache anymore and everything goes south.
  As a workaround we bring up the network ourselves, but then only DHCP works... Haven't had time to figure out how to make
  this work properly.
* It is stupid to have dropbear installed on the system all the time just for this. Something more clever could be thought out.
