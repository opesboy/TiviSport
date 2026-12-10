#!/bin/sh
set -eu
VERSION='1.0.9'
BASE='https://raw.githubusercontent.com/opesboy/TiviSport/main'
SHA256='ee107684e8f5d0d030441b5fdbf7261ef6d1b20c4f9cbb702b0f5673e1ba081c'
if command -v opkg >/dev/null 2>&1; then
    EXT=ipk
elif command -v dpkg >/dev/null 2>&1; then
    EXT=deb
else
    echo 'Unsupported package manager' >&2; exit 1
fi
DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT
FILE="TiviSport_${VERSION}_all.$EXT"
if command -v wget >/dev/null 2>&1; then
    wget -O "$DIR/$FILE" "$BASE/$FILE"
else
    curl -fL "$BASE/$FILE" -o "$DIR/$FILE"
fi
printf '%s  %s\n' "$SHA256" "$DIR/$FILE" | sha256sum -c -
if [ "$EXT" = ipk ]; then
    # --force-downgrade: boxes that have a newer test build (e.g. 1.0.11) still get this release
    opkg install --force-downgrade "$DIR/$FILE"
else
    dpkg -i "$DIR/$FILE"
fi
echo "TiviSport $VERSION installed. Restart Enigma2 GUI."
