#!/usr/bin/env bash
# Build the static library on Linux:
#   ./build-linux.sh [extra CMake options]
#
# Needs a C compiler, CMake 3.22+ and the OpenSSL development package:
#   Debian/Ubuntu: sudo apt install build-essential cmake libssl-dev
#   RHEL:          sudo dnf install gcc make cmake openssl-devel
#
# Optional environment variables:
#   BUILD_DIR    build folder        (default: build/linux)
#   INSTALL_DIR  lib/include output  (default: build/linux/install)
#   CONFIG       Release or Debug    (default: Release)
set -euo pipefail

SOURCE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="${BUILD_DIR:-$SOURCE_DIR/build/linux}"
INSTALL_DIR="${INSTALL_DIR:-$BUILD_DIR/install}"
CONFIG="${CONFIG:-Release}"

cmake -S "$SOURCE_DIR" -B "$BUILD_DIR" \
    -DCMAKE_BUILD_TYPE="$CONFIG" \
    -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
    -DBUILD_SHARED_LIBS=OFF \
    -DBUILD_STATIC_LIBS=ON \
    -DENABLE_SSL_SUPPORT=ON \
    -DBUILD_TOOLS=OFF \
    -DBUILD_EXAMPLES=OFF \
    -DBUILD_TESTING=OFF \
    "$@"

cmake --build "$BUILD_DIR" --parallel "$(nproc)"
cmake --install "$BUILD_DIR" --prefix "$INSTALL_DIR"

echo "Installed to $INSTALL_DIR"
