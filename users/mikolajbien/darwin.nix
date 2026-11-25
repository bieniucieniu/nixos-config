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
}
