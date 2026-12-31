# Tools that should exist on every machine (macOS laptop and Linux hosts).
#
# Everything listed here is installed through Nix on BOTH platforms, so do not
# also list these in `homebrew` in ../configuration.nix. Two package managers
# owning the same binary is how you get silent version mismatches.
#
# This file only covers packages. Shell setup lives in ./default.nix.
{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # Terminal / CLI tools.
    # drawtext needs these libraries; keep them explicit for the ff countdown.
    (ffmpeg.override {
      withFontconfig = true;
      withFreetype = true;
      withFribidi = true;
      withHarfbuzz = true;
    })
    git
    glow
    herdr
    htop
    jq
    neovim
    # nvim-treesitter uses Node to generate parsers whose grammars need code
    # generation (e.g. swift). Without it nvim errors on startup with
    # "Node JS not found: `node` is not executable!".
    nodejs
    restic
    ripgrep
    tmux
    tree
    # Swift's Tree-sitter grammar must be generated during parser installation.
    tree-sitter

    # zsh integration, sourced by the activation scripts in ./default.nix.
    zsh-autosuggestions
    zsh-completions
    zsh-syntax-highlighting
  ];
}
