#!/bin/bash
# Installs the patch + an apt hook so the patch is re-applied automatically
# after every tuxedo-drivers upgrade.
set -euo pipefail
[ "$EUID" -eq 0 ] || exec sudo "$0" "$@"
DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
install -Dm644 "$DIR/tuxedo-drivers-gigabyte-g5-mf5.patch" /usr/share/tuxedo-g5-mf5/tuxedo-drivers-gigabyte-g5-mf5.patch
install -Dm755 "$DIR/apply-patch.sh" /usr/local/sbin/tuxedo-g5-mf5-apply
cat > /etc/apt/apt.conf.d/99tuxedo-g5-mf5 <<'APT'
DPkg::Post-Invoke { "[ -x /usr/local/sbin/tuxedo-g5-mf5-apply ] && /usr/local/sbin/tuxedo-g5-mf5-apply || true"; };
APT
/usr/local/sbin/tuxedo-g5-mf5-apply
