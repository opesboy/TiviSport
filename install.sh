#!/bin/sh
set -eu
VERSION='1.0.10'
BASE='https://raw.githubusercontent.com/opesboy/TiviSport/main'
SHA256='8d5652d4c75b0e0ab91b76ba3c5dff132aa299a0b26fefd646df27b2d73b82a1'
# DreamOS is a dpkg/apt system; its "opkg" (when present) is only an apt wrapper that refuses .ipk
if command -v dpkg >/dev/null 2>&1 && [ -f /var/lib/dpkg/status ] && [ ! -f /var/lib/opkg/status ]; then
    EXT=deb
elif command -v opkg >/dev/null 2>&1; then
    EXT=ipk
elif command -v dpkg >/dev/null 2>&1; then
    EXT=deb
else
    echo 'Unsupported package manager' >&2; exit 1
fi
echo "TiviSport $VERSION installer"
DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT
FILE="TiviSport_${VERSION}_all.$EXT"
echo "Downloading $FILE ..."
# old receivers (DreamOS too) often have outdated CA certificates: retry without the certificate
# check - the SHA256 check below still protects the file
wget -O "$DIR/$FILE" "$BASE/$FILE" 2>/dev/null \
 || wget --no-check-certificate -O "$DIR/$FILE" "$BASE/$FILE" 2>/dev/null \
 || curl -fL "$BASE/$FILE" -o "$DIR/$FILE" 2>/dev/null \
 || curl -kfL "$BASE/$FILE" -o "$DIR/$FILE" \
 || { echo "Download failed: $BASE/$FILE" >&2; exit 1; }
printf '%s  %s\n' "$SHA256" "$DIR/$FILE" | sha256sum -c -
if [ "$EXT" = ipk ]; then
    # --force-downgrade: boxes that have a newer test build (e.g. 1.0.11) still get this release
    opkg install --force-downgrade "$DIR/$FILE"
else
    dpkg -i "$DIR/$FILE" || apt-get -f -y install
fi
echo "TiviSport $VERSION installed. Restart Enigma2 GUI."
