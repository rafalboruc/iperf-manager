#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

for command in git npm rpmbuild desktop-file-validate python3; do
    command -v "$command" >/dev/null 2>&1 || {
        echo "Missing required command: $command" >&2
        exit 1
    }
done

VERSION="$(python3 - <<'PY'
import re
from pathlib import Path
text = Path("core/constants.py").read_text(encoding="utf-8")
match = re.search(r"^DASHBOARD_VERSION = ['\"]([^'\"]+)['\"]", text, re.M)
if not match:
    raise SystemExit("Could not read DASHBOARD_VERSION from core/constants.py")
print(match.group(1))
PY
)"

SPEC_VERSION="$(awk '$1 == "Version:" { print $2; exit }' packaging/iperf-manager.spec)"
if [[ "$VERSION" != "$SPEC_VERSION" ]]; then
    echo "Version mismatch: core/constants.py is $VERSION but RPM spec is $SPEC_VERSION" >&2
    exit 1
fi

echo "=== Building frontend locally ==="
cd web/frontend
npm ci
npm run build
cd "$ROOT"

echo "=== Validating desktop entry locally ==="
desktop-file-validate packaging/iperf-manager.desktop

TOPDIR="$HOME/rpmbuild"
STAGING="$(mktemp -d)"
trap 'rm -rf "$STAGING"' EXIT
mkdir -p "$TOPDIR/SOURCES" "$TOPDIR/SPECS"

ARCHIVE_ROOT="iperf-manager-$VERSION"
mkdir -p "$STAGING/$ARCHIVE_ROOT"

echo "=== Preparing source archive from committed Git files ==="
git archive --format=tar HEAD | tar -xf - -C "$STAGING/$ARCHIVE_ROOT"
mkdir -p "$STAGING/$ARCHIVE_ROOT/web/frontend"
cp -a web/frontend/dist "$STAGING/$ARCHIVE_ROOT/web/frontend/"

tar -C "$STAGING" -czf "$TOPDIR/SOURCES/$ARCHIVE_ROOT.tar.gz" "$ARCHIVE_ROOT"
cp packaging/iperf-manager.spec "$TOPDIR/SPECS/iperf-manager.spec"

echo "=== Building RPM locally ==="
mkdir -p "$TOPDIR/RPMS/noarch"
rm -f "$TOPDIR/RPMS/noarch/iperf-manager-$VERSION-"*.noarch.rpm
rm -f "$TOPDIR/RPMS/noarch/iperf-manager-latest.noarch.rpm"
rpmbuild -ba "$TOPDIR/SPECS/iperf-manager.spec" --define "_topdir $TOPDIR"

RPM_PATH="$(find "$TOPDIR/RPMS/noarch" -maxdepth 1 -type f -name "iperf-manager-$VERSION-*.noarch.rpm" -print -quit)"
test -n "$RPM_PATH"
cp -f "$RPM_PATH" "$TOPDIR/RPMS/noarch/iperf-manager-latest.noarch.rpm"

echo
echo "RPM created:"
echo "  $RPM_PATH"
echo "  $TOPDIR/RPMS/noarch/iperf-manager-latest.noarch.rpm"
