{
  description = "NixOS and nix-darwin systems by mikolajbien";

  inputs = {
    # Primary nixpkgs repository used for all configurations.
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # NixOS on WSL
    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Declaratively installed Homebrew (for casks such as Whisky on darwin)
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
  };

  outputs =
    { nixpkgs, ... }@inputs:
    let
      # Overlays applied to every system.
      overlays = [ ];

      mkSystem = import ./lib/mksystem.nix {
        inherit overlays nixpkgs inputs;
      };
    in
    {
      nixosConfigurations.thinkpad = mkSystem "thinkpad" {
        system = "x86_64-linux";
        user = "mikolajbien";
      };

      nixosConfigurations.wsl = mkSystem "wsl" {
        system = "x86_64-linux";
        user = "mikolajbien";
        wsl = true;
        dev = true;
      };

      darwinConfigurations.mac-mini = mkSystem "mac-mini" {
        system = "aarch64-darwin";
        user = "mikolajbien";
        darwin = true;
        dev = true;
      };
    };
}
