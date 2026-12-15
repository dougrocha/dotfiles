#!/bin/bash

set -euo pipefail

# shellcheck source=SCRIPTDIR/../lib.sh
source "$DOTFILES_DIR/install/lib.sh"
# shellcheck source=SCRIPTDIR/../../default/lighting/lighting.sh
source "$DOTFILES_DIR/default/lighting/lighting.sh"

SERVICE_FILE="$DOTFILES_DIR/default/systemd/kraken/kraken-lcd.service"
CURRENT_IMAGE="$DOTFILES_DIR/default/systemd/kraken/images/current"

echo "NZXT Kraken LCD Image Setup"
echo "═══════════════════════════════════════════════════════════════════════════"
echo ""

if ! has liquidctl; then
    warn "liquidctl not found, install it first with paru -S liquidctl"
    exit 1
fi

if [[ ! -f "$SERVICE_FILE" ]]; then
    echo "✗ Error: Service file not found at $SERVICE_FILE"
    exit 1
fi

if [[ ! -L "$CURRENT_IMAGE" ]]; then
    echo "✗ Error: No current image set at $CURRENT_IMAGE"
    echo "  Run 'set-kraken-image <image-path>' first."
    exit 1
fi

echo "Current image: $(readlink -f "$CURRENT_IMAGE")"
echo ""
echo "Deploying service..."

lighting_ensure_lock

# A system unit has no %h, so fill in the repo path here.
sed "s|@DOTFILES_DIR@|$DOTFILES_DIR|g" "$SERVICE_FILE" |
    sudo tee /etc/systemd/system/kraken-lcd.service >/dev/null
sudo systemctl daemon-reload
sudo systemctl enable --now kraken-lcd.service

echo "✓ Kraken LCD service deployed successfully!"
echo ""
echo "Service Details:"
echo "───────────────────────────────────────────────────────────────────────────"
echo "  Status:   systemctl status kraken-lcd"
echo "  Logs:     journalctl -u kraken-lcd"
echo "  Disable:  sudo systemctl disable --now kraken-lcd"
echo ""
echo "To change the image later: set-kraken-image <new-image-path>"
echo "(takes effect immediately; also becomes the boot-time image)"

# vim: ft=sh
