#!/bin/bash
# Re-applies the GIGABYTE G5 MF5 patch to the installed tuxedo-drivers DKMS
# source (if missing) and rebuilds the modules for every installed kernel.
set -euo pipefail
[ "$EUID" -eq 0 ] || exec sudo "$0" "$@"

DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
PATCH="${PATCH:-$DIR/tuxedo-drivers-gigabyte-g5-mf5.patch}"
[ -f "$PATCH" ] || PATCH=/usr/share/tuxedo-g5-mf5/tuxedo-drivers-gigabyte-g5-mf5.patch

V=$(dkms status tuxedo-drivers 2>/dev/null | head -1 | cut -d/ -f2 | cut -d, -f1 | cut -d: -f1)
[ -n "$V" ] || { echo "tuxedo-drivers is not registered with DKMS"; exit 0; }
SRC=/usr/src/tuxedo-drivers-$V
FILE=$SRC/tuxedo_compatibility_check/tuxedo_compatibility_check.c

if grep -q '"G5 MF5"' "$FILE"; then
    echo "tuxedo-drivers $V already patched."
    exit 0
fi

patch -p1 -d "$SRC" < "$PATCH"
for K in $(ls /lib/modules); do
    [ -e "/lib/modules/$K/build" ] || continue
    dkms build   -m tuxedo-drivers -v "$V" -k "$K" --force
    dkms install -m tuxedo-drivers -v "$V" -k "$K" --force
done
echo "Done. Reboot (or reload the tuxedo modules) to pick up the patched drivers."
