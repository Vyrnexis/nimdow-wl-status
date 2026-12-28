#!/bin/bash
# Rebuild like the nimble / PKGBUILD build (release), then restart the running feeder.
set -e
cd "$(dirname "$(readlink -f "$0")")"
nim c -d:release --hints:off --path:"$(nimble path parsetoml)" -o:bin/nimdow-wl-status src/nimdow_wl_status.nim
# Process names are truncated to 15 chars ("nimdow-wl-statu"); match on that, not -f.
if pid=$(pgrep -o -x nimdow-wl-statu) && tr '\0' '\n' < "/proc/$pid/cmdline" | grep -qxF -- --stdout; then
    # A second one would fight over the bar.
    echo "The [status] command of nimdow-wl runs it: put bin/nimdow-wl-status there (or install it), then save the config."
    exit
fi
pkill -x nimdow-wl-statu || true
./bin/nimdow-wl-status &
