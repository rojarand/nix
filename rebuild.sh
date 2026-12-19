#!/usr/bin/env bash
set -euo pipefail

if [[ "${EUID}" -eq 0 ]]; then
  echo "Do not run this script with sudo. Run ./rebuild.sh as your normal user." >&2
  exit 1
fi

if ! command -v nix >/dev/null 2>&1; then
  if [[ -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]]; then
    # shellcheck source=/dev/null
    . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
  fi
fi
if ! command -v nix >/dev/null 2>&1; then
  printf 'Nix is not installed or is not available in PATH. Install it now with the Determinate Nix Installer? [y/N] '
  read -r install_nix
  if [[ "$install_nix" =~ ^[Yy]$ ]]; then
    curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix \
      | sh -s -- install
    if [[ -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]]; then
      # shellcheck source=/dev/null
      . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
    fi
  fi
fi
if ! command -v nix >/dev/null 2>&1; then
  echo "nix not found. Install Nix or add its profile to PATH (for example /nix/var/nix/profiles/default/bin)." >&2
  exit 1
fi

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
ln -sfn "$DIR" "$HOME/.dotfiles"
sudo /run/current-system/sw/bin/darwin-rebuild switch --flake "path:$DIR#mb-ran-6167"

case "${SHELL:-}" in
  */zsh) echo 'Rebuild complete. Run: source ~/.zshrc' ;;
  */bash) echo 'Rebuild complete. Run: source ~/.bashrc' ;;
  *) echo 'Rebuild complete. Source your shell configuration to load the changes in this terminal.' ;;
esac
