#!/usr/bin/env bash
# Build on Windows from Git Bash. Takes the same options as build-win.ps1:
#   ./build-win.sh [-Config Debug] [-InstallDir D:/sdk/rabbitmq-c]
set -euo pipefail

SOURCE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

exec powershell.exe -NoProfile -ExecutionPolicy Bypass \
    -File "$(cygpath -w "$SOURCE_DIR/build-win.ps1")" "$@"
