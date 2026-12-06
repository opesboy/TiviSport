#!/bin/sh
set -eu
VERSION='1.0.1'
BASE='https://raw.githubusercontent.com/opesboy/TiviSport/main'
SHA256='3ff7b3a418d5b7c9e1a1cc75a4dd751d562d4e648ff63b6d419bb897a6ee1b98'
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
