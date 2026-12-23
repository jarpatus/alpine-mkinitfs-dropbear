#!/bin/sh
#
# Dropbear password getter. Will spawn dropbear to get password via inbound SSH connection.
#
ovl="$1"
fifo="$2"
root="$3"
dropbear="$root/usr/sbin/dropbear"
dropbear_args="-F -e -E -m -B -j -k -p 22"
dropbear_host_key="$root/etc/mkinitfs/dropbear/dropbear_host_key"
dropbear_authorized_keys="$root/etc/mkinitfs/dropbear"

# Spawn dropbear, force command which will read password and output it to fifo
printf 'Starting dropbear for getting passphrase for %s...\n' "$ovl" >&2
ovl="$ovl" fifo="$fifo" "$dropbear" $dropbear_args \
	-r "$dropbear_host_key" \
	-D "$dropbear_authorized_keys" \
	-c 'printf "Enter passphrase for %s: " "$ovl"; read -r -s pass; printf "\n"; printf "%s\n" "$pass" > "$fifo"' \
	>&2 &
droppid=$!
printf 'Started dropbear (PID %s)\n' "$droppid" >&2

# Wait for kill from unpack_apkovl() and kill dropbear as well
trap 'echo Killing dropbear... >&2 ; kill "$droppid" 2>/dev/null' TERM EXIT
wait "$droppid"
