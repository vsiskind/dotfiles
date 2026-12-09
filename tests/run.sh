#!/bin/bash
# Test the desktop in a throwaway Arch Linux container:  tests/run.sh
# Photographs land in tests/out. Needs Docker.
set -e
cd "$(dirname "$0")/.."
here=$(pwd -W 2>/dev/null || pwd)
export MSYS_NO_PATHCONV=1
docker build -q -t rice-test tests > /dev/null
mkdir -p tests/out
docker run --rm -u root -v "$here:/d:ro" -v "$here/tests/out:/o" rice-test su rice -s /bin/bash -c "dbus-run-session -- bash /d/tests/inside.sh"
