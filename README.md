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
apk add alpine-sdk
abuild-keygen -a
```

Build .apk package and install it:

```
cd abuild/mkinitfs-dropbear
abuild checksum
abuild -r
apk add --allow-untrusted ~/packages/abuild/*/mkinitfs-dropbear-*.apk
```

# Configuration

## mkinitfs
Add "dropbear" to /etc/mkinitfs/mkinitfs.conf (example: /etc/mkinitfs/mkinitfs.conf.dropbear).

## dropbear
Generate Dropbear host keys: ```dropbearkey -t ed25519 -f dropbear_host_key```. An example host key is included, but for good
practice generate a new one regardless.

Only public key authentication is supported. Generate a client SSH key and add the public key to /etc/mkinitfs/dropbear/authorized_keys.

## lbu
Modify ```/etc/lbu/lbu.conf```, uncomment ```ENCRYPTION=$DEFAULT_CIPHER```, and optionally add ```PASSWORD=xxx``` to generate encrypted
apkovl archives. Don't forget to ```lbu commit```.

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
