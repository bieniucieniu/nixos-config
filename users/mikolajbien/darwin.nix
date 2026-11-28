{ pkgs, ... }:
{
  nix.settings.trusted-users = [
    "root"
    "mikolajbien"
  ];

  programs.fish.enable = true;

  users.users.mikolajbien = {
    home = "/Users/mikolajbien";
    shell = pkgs.fish;
  };

  system.primaryUser = "mikolajbien";

  # Installs Homebrew itself; nix-darwin's `homebrew` module manages packages.
  nix-homebrew = {
    enable = true;
    user = "mikolajbien";
    autoMigrate = true;
  };

  homebrew = {
    enable = true;
    taps = [ "frankea/whisky" ];
    casks = [
      # Maintained Whisky fork (https://frankea.github.io/Whisky/); the plain
      # "whisky" cask is the archived upstream app.
      "frankea/whisky/whisky"
    ];
    # Leave Homebrew packages not listed here alone ("zap" would remove them).
    onActivation.cleanup = "none";
  };
}
