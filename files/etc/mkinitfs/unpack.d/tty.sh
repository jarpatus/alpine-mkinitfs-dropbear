#!/bin/sh
#
# Get password from tty and output it to fifo. EOF is treated as empty password
# so that user cannot log himself out from tty by hitting ctrl+d while other
# blocking password getters are running.
#
ovl="$1"
fifo="$2"
root="$3"
pass=

# Find console device
tty=/dev/tty
printf '' 2>/dev/null > "$tty" || tty=/dev/console

# Wait for a while so password prompt will appear to console after messages from
# other password getters
sleep 1

# Prompt for password
printf 'Enter passphrase for %s: ' "$ovl" > "$tty"
read -r -s pass < "$tty"
printf '\n' > "$tty"

# Write password to fifo
printf '%s\n' "$pass" > "$fifo"
