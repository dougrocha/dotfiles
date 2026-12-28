#!/bin/bash

set -euo pipefail

DOTFILES_DIR="${DOTFILES_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
source "$DOTFILES_DIR/install/lib.sh"

OPENRGB_DIR="$BUILD_DIR/openrgb-src"

mkdir -p "$BUILD_DIR"

sync_repo "$OPENRGB_DIR" https://gitlab.com/CalcProgrammer1/OpenRGB.git master
cd "$OPENRGB_DIR"

commit=$(git rev-parse HEAD)

if needs_build openrgb "$commit" "$OPENRGB_DIR/openrgb"; then
    git clean -xfdq
    qmake6 OpenRGB.pro
    make -j"$(nproc)"
    mark_built openrgb "$commit"
else
    info "openrgb already built at ${commit:0:8}"
fi

# vim: ft=sh
