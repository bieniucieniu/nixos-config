{
  isWSL,
  inputs,
  currentSystemName,
  ...
}:

{
  config,
  lib,
  pkgs,
  ...
}:

let
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
  isLinux = pkgs.stdenv.hostPlatform.isLinux;
in
{
  home.stateVersion = "25.05";

  #---------------------------------------------------------------------
  # Packages
  #---------------------------------------------------------------------

  home.packages = [
    pkgs.bottom
    pkgs.fzf
    pkgs.lazygit
    pkgs.ripgrep
    pkgs.tmux
    pkgs.zoxide
    pkgs.zig
    pkgs.nixfmt
  ]
  ++ (lib.optionals (isDarwin || isWSL) [
    # Development tooling
    pkgs.devenv
    pkgs.fnm
    pkgs.go
    pkgs.bun
    pkgs.biome
    pkgs.tree-sitter
    pkgs.nil
    pkgs.openapi-generator-cli
    pkgs.sqlc
    pkgs.kubectl
    pkgs.fluxcd
    pkgs.k9s
  ])
  ++ (lib.optionals isDarwin [
    pkgs.cocoapods
    pkgs.mpv
    pkgs.watch
  ])
  ++ (lib.optionals (isLinux && !isWSL) [
    pkgs.mpv
    pkgs.qbittorrent
    pkgs.ghostty
    pkgs.google-chrome
    pkgs.unzip
    pkgs.kdePackages.kate
  ]);

  #---------------------------------------------------------------------
  # Env vars and dotfiles
  #---------------------------------------------------------------------

  home.sessionVariables = {
    EDITOR = "nvim";
  };

  #---------------------------------------------------------------------
  # Programs
  #---------------------------------------------------------------------

  programs.fish.enable = true;

  programs.git.enable = true;

  programs.gh.enable = true;

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    withRuby = false;
    withPython3 = false;
  };
}
