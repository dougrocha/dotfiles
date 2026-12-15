# shellcheck shell=bash
# shellcheck disable=SC2034  # used by the scripts that source this file
# kraken-lcd.service runs as root, so the state lives under the home of the
# user who owns the dotfiles, not $HOME.

lighting_dotfiles_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
lighting_owner="$(stat -c %U "$lighting_dotfiles_dir")"
lighting_home="$(getent passwd "$lighting_owner" | cut -d: -f6)" || lighting_home=""
if [[ -z $lighting_home ]]; then
    echo "Error: can't find the home of the dotfiles owner" >&2
    exit 1
fi

lighting_state_dir="$lighting_home/.local/state/lighting"
lighting_state_file="$lighting_state_dir/current"
lighting_lock_file="$lighting_state_dir/lock"
lighting_openrgb_bin="${BUILD_DIR:-$lighting_home/builds}/openrgb-src/openrgb"

as_lighting_owner() {
    if ((EUID == 0)); then
        runuser -u "$lighting_owner" -- "$@"
    else
        "$@"
    fi
}

lighting_ensure_lock() {
    if [[ -e $lighting_lock_file ]]; then
        return 0
    fi
    as_lighting_owner mkdir -p "$lighting_state_dir" &&
        as_lighting_owner touch "$lighting_lock_file"
}

# Holds the lock on fd 9 until the script exits. Callers of set-lighting skip
# it through LIGHTING_LOCKED.
lighting_lock() {
    if [[ -n ${LIGHTING_LOCKED:-} ]]; then
        return 0
    fi
    if ! lighting_ensure_lock; then
        echo "Warning: can't create $lighting_lock_file, running without the lighting lock" >&2
        return 0
    fi
    exec 9<"$lighting_lock_file"
    flock 9
    export LIGHTING_LOCKED=1
}
