{
  isDarwin,
  isWSL,
  isLinux,
  isDev,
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
  # Location of this repo on every machine. Dotfiles are symlinked out of the
  # store so they stay writable and edits apply without a rebuild.
  dotfilesDir = "${config.home.homeDirectory}/nixos-config/dotfiles";
  link = path: config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/${path}";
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
    # Plain neovim: programs.neovim would generate nvim/init.lua and clash
    # with the symlinked dotfiles/nvim.
    pkgs.neovim
    pkgs.tailscale
  ]
  ++ (lib.optionals isDev [
    # Development tooling
    pkgs.devenv
    pkgs.fnm
    pkgs.go
    pkgs.biome
    # pkgs.claude-code
    pkgs.nodejs_26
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
  ++ (lib.optionals isLinux [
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

  # Plain config files from ./dotfiles.
  xdg.configFile."nvim".source = link "nvim";
  xdg.configFile."ghostty".source = link "ghostty";

  # Claude Code global instructions. Only this file is managed: Claude writes
  # its own state elsewhere in ~/.claude.
  home.file.".claude/CLAUDE.md" = lib.mkIf isDev { source = link "claude/CLAUDE.md"; };

  # fish: home-manager owns config.fish (integrations), so link the subdirs and
  # source the user config.fish from it.
  xdg.configFile."fish/conf.d".source = link "fish/conf.d";
  xdg.configFile."fish/functions".source = link "fish/functions";

  # fish completions are not kept in the repo: generate them on every switch
  # for whichever CLIs are installed.
  home.activation.fishCompletions = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    dir="${config.xdg.configHome}/fish/completions"
    # Older generations linked this dir into the repo; make it a real dir.
    if [ -L "$dir" ]; then run rm "$dir"; fi
    run ${pkgs.bash}/bin/bash ${../../scripts/gen-fish-completions.sh} "$dir"
  '';

  #---------------------------------------------------------------------
  # Programs
  #---------------------------------------------------------------------

  programs.fish = {
    enable = true;
    shellInit = ''
      source ${dotfilesDir}/fish/config.fish
    '';
  };

  programs.git.enable = true;

  programs.gh.enable = true;

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
