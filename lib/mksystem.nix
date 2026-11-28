# This function creates a NixOS or nix-darwin system for a particular
# machine and user.
{
  nixpkgs,
  overlays,
  inputs,
}:

name:
{
  system,
  user,
  darwin ? false,
  wsl ? false,
  dev ? false,
}:

let
  # True if this is a nix-darwin system.
  isDarwin = darwin;

  # True if this is a WSL system.
  isWSL = wsl;

  # True if this is a native (non-WSL) Linux system.
  isLinux = !darwin && !wsl;

  # True if this system should get development tooling.
  isDev = dev;

  # The config files for this system.
  machineConfig = ../machines/${name}.nix;
  userOSConfig = ../users/${user}/${if darwin then "darwin" else "nixos"}.nix;
  userHMConfig = ../users/${user}/home-manager.nix;

  # NixOS vs nix-darwin functions
  systemFunc = if darwin then inputs.darwin.lib.darwinSystem else nixpkgs.lib.nixosSystem;
  home-manager =
    if darwin then inputs.home-manager.darwinModules else inputs.home-manager.nixosModules;

  inherit (nixpkgs.lib) optionals;
in
systemFunc {
  inherit system;

  modules = [
    # Apply our overlays first so they are available globally.
    { nixpkgs.overlays = overlays; }

    # Allow unfree packages.
    { nixpkgs.config.allowUnfree = true; }
  ]
  ++ optionals isWSL [
    inputs.nixos-wsl.nixosModules.wsl
  ]
  ++ optionals isDarwin [
    inputs.nix-homebrew.darwinModules.nix-homebrew
  ]
  ++ [
    machineConfig
    userOSConfig
    home-manager.home-manager
    {
      home-manager.useGlobalPkgs = true;
      home-manager.useUserPackages = true;
      # Back up pre-existing unmanaged dotfiles instead of failing activation.
      home-manager.backupFileExtension = "hm-bak";
      home-manager.users.${user} = import userHMConfig {
        inherit
          isDarwin
          isWSL
          isLinux
          isDev
          inputs
          ;
        currentSystemName = name;
      };
    }

    # Expose extra arguments so modules can parameterize on them.
    {
      config._module.args = {
        currentSystem = system;
        currentSystemName = name;
        currentSystemUser = user;
        inherit
          isDarwin
          isWSL
          isLinux
          isDev
          inputs
          ;
      };
    }
  ];
}
