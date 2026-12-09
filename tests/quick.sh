#!/bin/bash
# Just the essentials: does it load, and does the lock screen unlock?  (about 40 seconds)
cd "$(dirname "$0")/.." || exit 1
here=$(pwd -W 2>/dev/null || pwd)
mkdir -p tests/out
MSYS_NO_PATHCONV=1 docker run --rm -u root -e RICE_QUICK=1 -v "$here:/d:ro" -v "$here/tests/out:/o" rice-test su rice -s /bin/bash -c "dbus-run-session -- bash /d/tests/inside.sh"
