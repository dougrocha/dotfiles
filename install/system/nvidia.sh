#!/bin/bash

set -euo pipefail

if ! grep -q "^\[multilib\]" /etc/pacman.conf; then
    echo "Enabling multilib repository..."
    sudo tee -a /etc/pacman.conf > /dev/null << 'EOF'

[multilib]
Include = /etc/pacman.d/mirrorlist
EOF
    sudo pacman -Syu --noconfirm
fi

paru -S --noconfirm --needed \
    linux-headers \
    nvidia-open-dkms \
    nvidia-utils \
    lib32-nvidia-utils \
    nvidia-settings \
    libva-nvidia-driver \
    dkms

# See the comment in this file for why, and when to remove it.
sudo install -Dm644 "$DOTFILES_DIR/default/modprobe/nvidia-flip-sync.conf" /etc/modprobe.d/nvidia-flip-sync.conf
