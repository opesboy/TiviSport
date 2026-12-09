#!/bin/sh
set -eu
VERSION='1.0.8'
BASE='https://raw.githubusercontent.com/opesboy/TiviSport/main'
SHA256='11be078f3e0eb6092d8a2dfed86b2ce8d8d596eaa722e11340947b2967ab401d'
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
