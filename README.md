## Installation

This repository uses [Nix](https://nixos.org/) flakes, `nix-darwin` for macOS,
and [Home Manager](https://github.com/nix-community/home-manager) for user
configuration. The rebuild scripts can install Nix for you with the
[Determinate Nix Installer](https://github.com/DeterminateSystems/nix-installer)
when it is missing.

Install the repository and run the script for your platform:

### macOS

```bash
git clone <repository-url> ~/.dotfiles
cd ~/.dotfiles
./rebuild.sh
```

### Linux

```bash
git clone <repository-url> ~/.dotfiles
cd ~/.dotfiles
./rebuild-linux.sh
```

If Nix is not installed or is not in `PATH`, the script asks whether to run:

```bash
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
```

The installer may ask for your password and may require a new terminal or a
shell profile reload. You can also install Nix manually first, then rerun the
appropriate rebuild script. Do not run either rebuild script with `sudo`.

## macOS

After the initial setup, run:

```bash
./rebuild.sh
```

Check the nix config:
```bash
nix flake check --no-build
```

## Linux

On a Linux machine, apply the Home Manager configuration instead of the
nix-darwin one:

```bash
./rebuild-linux.sh
```

This selects `homeConfigurations.<current account>`, links the repository to
`~/.dotfiles`, and installs the packages from `home/default.nix` into
`~/.nix-profile`. Supported Linux accounts, and the platform and home directory
for each one, are listed in `linuxHosts` in `flake.nix`.

## Shared tools

Both machines apply the same Home Manager configuration, so tools that should
exist everywhere are listed once in `home/common.nix` (currently `ffmpeg`,
`git`, `herdr`, `neovim`, `ripgrep`, `tmux` and the zsh plugins).

- Do not also list these in `homebrew.brews` in `configuration.nix`.
- Keep `homebrew` for macOS-only GUI apps and tools that nixpkgs does not have
  (for example the `wezterm` cask and `jira-cli`).
- Packages missing from the pinned 26.05 release (such as `herdr`) are pulled
  from the `nixpkgs-unstable` input through the overlay in `flake.nix`. Add a
  name to `unstablePackages` there to expose another one as `pkgs.<name>`.
- `~/.config/herdr/config.toml` is linked from the repository, but the rest of
  `~/.config/herdr` is runtime state. Never link the whole directory, or herdr
  will write sockets into the repo and `nix flake` will fail on them.
