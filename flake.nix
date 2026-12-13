{
  description = "A very basic flake";
  # before creating a new configuration run 'nix flake check --impure' in the flake directory
  inputs = {
    nixpkgs      = { url = "github:nixos/nixpkgs?ref=nixos-unstable"; };
    # Floorp was dropped from nixpkgs on 2026-11-27. Pin the last revision that
    # still ships floorp-bin so modulePkgs.nix keeps working.
    nixpkgs-floorp = { url = "github:nixos/nixpkgs/84ac67981fdfac7214f4d0e84d37c0697a438af0"; };
    sops-nix     = { url = "github:Mic92/sops-nix";                       inputs.nixpkgs.follows = "nixpkgs"; };
    home-manager = { url = "github:nix-community/home-manager";           inputs.nixpkgs.follows = "nixpkgs"; };
    nixvim       = { url = "github:nix-community/nixvim";                 inputs.nixpkgs.follows = "nixpkgs"; };
    bootvine     = { url = "git+https://codeberg.org/wvhulle/bootvine";   inputs.nixpkgs.follows = "nixpkgs"; };
    hyprshot     = { url = "github:hyprwm/hyprscreenshot";                inputs.nixpkgs.follows = "nixpkgs"; };
    hyprtoolkit  = { url = "github:hyprwm/hyprtoolkit";                   inputs.nixpkgs.follows = "nixpkgs"; };
    hyprgraphics = { url = "github:hyprwm/hyprgraphics";                  inputs.nixpkgs.follows = "nixpkgs"; };
    hyprland     = { url = "github:hyprwm/Hyprland";                      inputs.nixpkgs.follows = "nixpkgs"; };
    hyprcursor   = { url = "github:hyprwm/hyprcursor";                    inputs.nixpkgs.follows = "nixpkgs"; };
    hyprlock     = { url = "github:hyprwm/hyprlock";                      inputs.nixpkgs.follows = "nixpkgs"; };
    hypriv       = { url = "github:hyprwm/hypriv";                        inputs.nixpkgs.follows = "nixpkgs"; };
    strata       = { url = "github:lgse/strata";                          inputs.nixpkgs.follows = "nixpkgs"; };
  };

  outputs = inputs@{ self, nixpkgs, ... }:
  let
    hostName     = "nest";
    userName     = "feather";
    stateVersion = "26.05";

    # Build a NixOS system. Everything that is shared lives here; callers
    # only supply the bits that actually differ between hosts.
    mkHost = { stateVersion ? [], homeStateVersion ? [], hardwareModule ? [], systemModules ? [], homeModules ? [] }:
      nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs stateVersion userName hostName; };
        modules = [
          inputs.bootvine.nixosModules.default
          inputs.sops-nix.nixosModules.sops
          { nixpkgs.overlays = [ ]; }
        ]
        ++ systemModules
        ++ [
          inputs.home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs       = true;
              useUserPackages     = true;
              backupFileExtension = "backup";
              extraSpecialArgs    = { inherit inputs userName; };
              users.${userName} = {
                imports = homeModules;
              };
            };
          }
        ];
      };
  in
  {
    nixosConfigurations = {
      # wsl      = mkHost { };
      # host1    = mkHost {
      #   hardwareModule = [];
      #   systemModules  = [];
      #   homeModules    = [];
      # };
      # hyprland = mkHost { systemModules = [ ./Profiles/profileHyprland/moduleHyprland.nix ]; };
      canary = mkHost { systemModules = [ ./modulesHosts/Host1/moduleHost1.nix ]; homeModules = [ ./modulesHosts/Host1/homeHost1.nix ]; };
      # noctalia = mkHost { systemModules = [ ./Profiles/profileNoctalia/moduleNoctalia.nix ]; };
      # mangowm  = mkHost { systemModules = [ ./Profiles/profileMangowm/moduleMangowm.nix ]; };
      # niri     = mkHost { systemModules = [ ./Profiles/profileNiri/moduleNiri.nix ]; };

      # gnome = mkHost {
      #   systemModules     = [ ./Profiles/profileGnome/moduleGnome.nix ];
      #   homeModules = [ ./Profiles/profileGnome/homeGnome.nix ];
      # };
    };
  };
}


# TODO
# set userName, hostName, homeStateVersion and systemStateVersion from the flake
# hostName should be the same as the profile name
