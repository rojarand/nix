#!/usr/bin/env bash
set -euo pipefail

# Using sudo would update root's profile instead of the invoking user's
# profile. Running directly as root (for example in a container) is fine.
if [[ -n "${SUDO_USER:-}" ]]; then
  echo "Do not run this script with sudo. Run ./rebuild-linux.sh as the user whose profile should be updated." >&2
  exit 1
fi

# Non-login shells (and some containers) do not load the Nix profile, so make
# sure `nix` is available before using it.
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
flake="git+file://${DIR}"
user="$(id -un)"

ln -sfn "$DIR" "$HOME/.dotfiles"
nix run "${flake}#home-manager" -- switch --flake "${flake}#${user}"

case "${SHELL:-}" in
  */zsh) echo 'Rebuild complete. Run: source ~/.zshrc' ;;
  */bash) echo 'Rebuild complete. Run: source ~/.bashrc' ;;
  *) echo 'Rebuild complete. Source your shell configuration to load the changes in this terminal.' ;;
esac
