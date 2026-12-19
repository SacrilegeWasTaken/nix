# Dotfiles from repo dotfiles/: common (both), darwin (macOS only), nixos (Linux only).
# Path dotfilesDir is passed from the flake (self + "/dotfiles").
{ config, pkgs, lib, dotfilesDir ? null, ... }:

lib.mkIf (dotfilesDir != null) {
  # ---------- Common (Darwin + NixOS) ----------
  xdg.configFile = lib.mkMerge [
    {
      "starship.toml".source = dotfilesDir + "/common/starship.toml";
      "zed" = { source = dotfilesDir + "/common/zed"; force = true; };
      "neofetch/config.conf".source = dotfilesDir + "/common/config.conf";
    }
    # ---------- Darwin only ----------
    (lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
      "aerospace/aerospace.toml".source = dotfilesDir + "/darwin/aerospace.toml";
      "tmux/tmux.conf".source = dotfilesDir + "/darwin/tmux.conf";
    })
    # ---------- NixOS (Linux) only ----------
    (lib.mkIf (! pkgs.stdenv.hostPlatform.isDarwin) {
      "tmux/tmux.conf".source = dotfilesDir + "/nixos/tmux.conf";
    })
  ];

  # OLoveBar writes settings atomically, replacing symlinks with regular files.
  home.activation.seedOlovebarConfig = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin (
    lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      olovebarConfig="$HOME/.config/olovebar/olovebar.toml"
      if [ ! -e "$olovebarConfig" ] && [ ! -L "$olovebarConfig" ]; then
        run mkdir -p "$(dirname "$olovebarConfig")"
        run install -m 600 ${lib.escapeShellArg (dotfilesDir + "/darwin/olovebar.toml")} "$olovebarConfig"
      fi
    ''
  );

  # tmux: Darwin and NixOS have different files
  home.file.".tmux.conf".source = dotfilesDir + (
    if pkgs.stdenv.hostPlatform.isDarwin then "/darwin/tmux.conf" else "/nixos/tmux.conf"
  );

  # Claude Code: global context (see dotfiles/common/claude/CLAUDE.md).
  home.file.".claude/CLAUDE.md".source = dotfilesDir + "/common/claude/CLAUDE.md";
}
