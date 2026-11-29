#!/usr/bin/env bash
# find_rb.sh — list every .rb (Ruby) file on this computer.
# Usage:
#   ./find_rb.sh            # search the whole filesystem (starting at /)
#   ./find_rb.sh ~/code     # search a specific directory instead
#   sudo ./find_rb.sh       # include folders your user can't normally read

START_DIR="${1:-/}"

# -type f        only regular files
# -iname '*.rb'  match .rb, case-insensitive (.RB, .Rb, ...)
# 2>/dev/null    hide "Permission denied" noise
# -prune         skip virtual/system dirs that are slow or pointless to scan
find "$START_DIR" \
  \( -path /proc -o -path /sys -o -path /dev -o -path /System/Volumes \) -prune -o \
  -type f -iname '*.rb' -print 2>/dev/null
