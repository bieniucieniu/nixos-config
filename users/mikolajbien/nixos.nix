{ pkgs, ... }:
{
  # Make fish completions from installed packages available.
  environment.pathsToLink = [ "/share/fish" ];

  # Minimal system-wide base; user tools live in home-manager.nix.
  environment.systemPackages = [ pkgs.git ];

  programs.fish.enable = true;

  users.users.mikolajbien = {
    isNormalUser = true;
    description = "mikolajbien";
    home = "/home/mikolajbien";
    extraGroups = [ "wheel" ];
    shell = pkgs.fish;
  };
}
