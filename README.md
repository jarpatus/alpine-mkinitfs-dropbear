# Alpine Linux (diskless) initramfs dropbear support
Adds SSH (dropbear) support to Alpine Linux' initramfs. To be used in diskless installation to decryp encrypted 
apkovl archive on boot via SSH.

# Use cases
You can run diskless Alpine Linux installation with what is almost like full disk encryption as your apkovl files are encrypted.
You can then also full disk encrypt all remaining drives using technology of your choice and decrypt them from /etc/fstab, 
/etc/local.d or so.

# Requirements
Package ```dropbear``` must be installed (so that it can be included to initramfs). Don't enable dropbear service 
(unless you need it of course).

# Installation

## Patch init
Stock Alpine init script /usr/share/mkinitfs/initramfs-init must be patched to support customizations. File 
./usr/share/mkinitfs/initramfs-init.hook.patch contains necessary change. 

Sadly every time Alpine provides new version of the file, it needs to be re-patched. Since we are diskless, 
script must be re-patched on every boot too (I don't think it is good idea to add patched version to apkovl).

./usr/local/sbin/mkinitfs-dropbear is a script which applies patch, runs mkinitfs and reverts patch. Of course,
since we are diskless, this file does not persist either.

It is possible to copy these files to persistent storage or to add the to apkovl, however you want.

## mkinitfs files
Copy all files from ./etc to /etc and fix permissions:

```
cp -uva ./etc /
chmod go-rwx /etc/mkinitfs/dropbear/dropbear_host_key*
chmod +x /etc/mkinitfs/unpack.d/*.sh
````

Add "dropbear" to /etc/mkinitfs/mkinitfs.conf (example: /etc/mkinitfs/mkinitfs.conf.dropbear).

Generate Dropbear host keys: ```dropbearkey -t ed25519 -f dropbear_host_key```. Example host key is included but for good
practice generate new one in any case.

Only certificate based authentication is supported. Generate client SSH key and add public key to /etc/mkinitfs/dropbear/authorized_keys.

Don't forget to ```lbu commit```.

## lbu
Modify ```/etc/lbu/lbu.conf``` and add uncomment ```ENCRYPTION=$DEFAULT_CIPHER``` and optionally add ```PASSWORD=xxx``` to generate encrypted
apkovl archives.  Don't forget to ```lbu commit```

# Recovery
We DO modifu how apkovl is unpacked and in case of bugs, problems or so you may lock yourself out. Always have recovery method available 
(grub menu entry with old kernel and/or initramfs), bootable USB etc.

# Problems
* If ip=xxx kernel option is added then init script won't work with local package cache anymore and everything goes south. 
  As a workround we bring up network by ourselved but then only DHCP does work... Have had no time to figure out how to make 
  this work.
* It is stupid to have dropbear installed to the system just for this. Something more clever could be thought out.
