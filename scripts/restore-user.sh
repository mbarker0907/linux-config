#!/bin/bash
set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "==> Restoring shell configuration..."
install -Dm644 "$REPO_DIR/home/.bashrc" "$HOME/.bashrc"
install -Dm644 "$REPO_DIR/home/.bash_profile" "$HOME/.bash_profile"

echo "==> Restoring user configuration..."
cp -a "$REPO_DIR/home/.config/." "$HOME/.config/"

echo "==> Restoring local scripts..."
mkdir -p "$HOME/.local/bin"
cp -a "$REPO_DIR/home/.local/bin/." "$HOME/.local/bin/"
chmod +x "$HOME/.local/bin/"*

echo
echo "==> User configuration restored."
