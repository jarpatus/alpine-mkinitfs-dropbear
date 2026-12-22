# Alpine Linux (diskless) initramfs dropbear support
Adds SSH (dropbear) support to Alpine Linux's initramfs. To be used in a diskless installation to decrypt an encrypted
apkovl archive on boot via SSH.

# Use cases
You can run a diskless Alpine Linux installation with what is almost like full disk encryption, as your apkovl files are encrypted.
You can then also fully encrypt all remaining drives using the technology of your choice and decrypt them from /etc/fstab,
/etc/local.d, or similar.

# Requirements
Package ```dropbear``` must be installed (so that it can be included in the initramfs). Don't enable the dropbear service
(unless you need it, of course).

# Installation

## Patch init
The stock Alpine init script /usr/share/mkinitfs/initramfs-init must be patched to support customizations. File
./usr/share/mkinitfs/initramfs-init.hook.patch contains the necessary change.

Sadly, every time Alpine provides a new version of the file, it needs to be re-patched. Since we are diskless,
the script must be re-patched on every boot too (I don't think it is a good idea to add a patched version to the apkovl).

./usr/local/sbin/mkinitfs-dropbear is a script which applies the patch, runs mkinitfs, and reverts the patch. Of course,
since we are diskless, this file does not persist either.

It is possible to copy these files to persistent storage or to add them to the apkovl, however you want.

## mkinitfs files
Copy all files from ./etc to /etc and fix permissions:

```
cp -uva ./etc /
chmod go-rwx /etc/mkinitfs/dropbear/dropbear_host_key*
chmod +x /etc/mkinitfs/unpack.d/*.sh
```

Add "dropbear" to /etc/mkinitfs/mkinitfs.conf (example: /etc/mkinitfs/mkinitfs.conf.dropbear).

Generate Dropbear host keys: ```dropbearkey -t ed25519 -f dropbear_host_key```. An example host key is included, but for good
practice generate a new one regardless.

Only public key authentication is supported. Generate a client SSH key and add the public key to /etc/mkinitfs/dropbear/authorized_keys.

Don't forget to ```lbu commit```.

## lbu
Modify ```/etc/lbu/lbu.conf```, uncomment ```ENCRYPTION=$DEFAULT_CIPHER```, and optionally add ```PASSWORD=xxx``` to generate encrypted
apkovl archives. Don't forget to ```lbu commit```.

# Recovery
We DO modify how the apkovl is unpacked, and in case of bugs or other problems, you may lock yourself out. Always have a recovery method available
(grub menu entry with an old kernel and/or initramfs, bootable USB, etc.).

# Problems
* If the ip=xxx kernel option is added, the init script won't work with the local package cache anymore and everything goes south.
  As a workaround we bring up the network ourselves, but then only DHCP works... Haven't had time to figure out how to make
  this work properly.
* It is stupid to have dropbear installed on the system just for this. Something more clever could be thought out.
