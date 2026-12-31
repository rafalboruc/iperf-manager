#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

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

command -v rpm >/dev/null 2>&1 || {
    echo "RPM tools are required to determine the package filename." >&2
    exit 1
}
command -v gh >/dev/null 2>&1 || {
    echo "GitHub CLI (gh) is required to publish the release." >&2
    exit 1
}

RPM_DIR="$HOME/rpmbuild/RPMS/noarch"
RELEASE_TEMPLATE="$(awk '$1 == "Release:" { print $2; exit }' packaging/iperf-manager.spec)"
RELEASE_NUMBER="$(printf '%s' "$RELEASE_TEMPLATE" | sed 's/%.*//')"
RPM_DIST="$(rpm --eval '%{?dist}')"
VERSIONED_RPM="$RPM_DIR/iperf-manager-$VERSION-$RELEASE_NUMBER$RPM_DIST.noarch.rpm"
LATEST_RPM="$RPM_DIR/iperf-manager-latest.noarch.rpm"
test -s "$VERSIONED_RPM" || {
    echo "Missing RPM: $VERSIONED_RPM" >&2
    exit 1
}
test -s "$LATEST_RPM" || {
    echo "Missing RPM: $LATEST_RPM" >&2
    exit 1
}

echo "Publishing iperf-manager v$VERSION from the current main branch."
echo "This uploads the RPMs to GitHub Releases; it does not run tests."
gh release create "v$VERSION" \
    "$VERSIONED_RPM" \
    "$LATEST_RPM" \
    --title "iperf-manager v$VERSION" \
    --target main \
    --notes "Fedora desktop RPM. Install with: sudo dnf install -y https://github.com/rafalboruc/iperf-manager/releases/latest/download/iperf-manager-latest.noarch.rpm"
