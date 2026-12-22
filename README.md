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
./patch/initramfs-init.hook.patch contains necessary changes. 

Sadly every time Alpine provides new version of the file, it needs to be re-patched. On diskless Alpine init 
script must be re-patched on every boot too. Best to use script for mkinitfs 

## Copy files
Copy all files from ./root/etc to /etc. Add "dropbear" to /etc/mkinitfs/mkinitfs.conf (example: /etc/mkinitfs/mkinitfs.conf.dropbear).

## Generate host key
Generate Dropbear host keys: ```dropbearkey -t ed25519 -f dropbear_host_key```. Example host key is included but for good
practice generate new one in any case.

## Authentication
Only certificate based authentication is supported. Generate client SSH key and add public key to /etc/mkinitfs/dropbear/authorized_keys.

## lbu
Modify ```/etc/lbu/lbu.conf``` and add uncomment ```ENCRYPTION=$DEFAULT_CIPHER``` and add ```PASSWORD=xxx``` to generate encrypted
apkovl archives.  Don't forget to ```lbu commit```

## Update initramfs
For some reason update-kernel and mk



# Recovery

# Problems
* If ip=xxx kernel option is added then init script won't work with local package cache anymore and everything goes south. As a workround we bring up network by ourselved but then only DHCP does work... Have had no time to figure out how to make this work.
 Perhaps it would be good 
* idea to install dropbear only temprarily in build script if not used...
