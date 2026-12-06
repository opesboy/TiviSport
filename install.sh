#!/bin/sh
set -eu
VERSION='1.0.3'
BASE='https://raw.githubusercontent.com/opesboy/TiviSport/main'
SHA256='1d5f52bdb7d2e18a11cca473a6558a88948182e256ba3dc13a76c67031202f47'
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
    opkg install "$DIR/$FILE"
else
    dpkg -i "$DIR/$FILE"
fi
echo "TiviSport $VERSION installed. Restart Enigma2 GUI."
