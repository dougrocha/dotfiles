#!/bin/bash

set -euo pipefail

DOTFILES_DIR="${DOTFILES_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
source "$DOTFILES_DIR/install/lib.sh"

# just comes from mise, and slangc from a package that only a login shell puts on PATH.
export PATH="$HOME/.local/share/mise/shims:$PATH:/opt/shader-slang-bin/bin"

SCREENSAVER_DIR="$BUILD_DIR/screensaver"

mkdir -p "$BUILD_DIR"

sync_repo "$SCREENSAVER_DIR" https://github.com/dougrocha/screensaver.git main
cd "$SCREENSAVER_DIR"

commit=$(git rev-parse HEAD)

if needs_build screensaver "$commit" "$HOME/.local/bin/screensaver"; then
    just install
    mark_built screensaver "$commit"
else
    info "screensaver already built at ${commit:0:8}"
fi

# vim: ft=sh
