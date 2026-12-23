#!/bin/sh
set -u
cd "$(dirname "$0")/.."

ROOT="$PWD/files"
repofile=/dev/null
MOCK=
apk() { return 0; }
configure_ip() { return 0; }
. files/etc/mkinitfs/initramfs-init.func

ovl="${1:-}"
dest="${2:-$(mktemp -d)}"
mkdir -p "$dest"

if [ -z "$ovl" ]; then
	gendir=$(mktemp -d)
	trap 'rm -rf "$gendir"' EXIT
	echo "hello from apkovl" > "$gendir/etc_test"
	tar -C "$gendir" -czf - etc_test | openssl enc -aes-256-cbc -pass pass:testpass123 -out "$gendir/apkovl.aes-256-cbc"
	ovl="$gendir/apkovl.aes-256-cbc"
	echo "generated throwaway apkovl at $ovl (passphrase: testpass123)"
fi

echo "unpack_apkovl $ovl $dest"
unpack_apkovl "$ovl" "$dest"
echo "ret=$? errstr=[$errstr] ovlfiles=[$ovlfiles]"
ls -la "$dest"
