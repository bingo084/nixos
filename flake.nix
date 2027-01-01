{
  description = "Bingo's NixOS configuration";
  inputs = {
    nixpkgs.url = "git+https://github.com/NixOS/nixpkgs?ref=nixos-unstable&shallow=1";

    monique = {
      url = "github:ToRvaLDz/monique";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-packages = {
      url = "github:bingo084/nix-packages";
      flake = false;
    };

    xremap = {
      url = "github:xremap/nix-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  outputs = {
    nixpkgs,
    monique,
    xremap,
    nix-packages,
    home-manager,
    ...
  }: let
    importModules = import ./lib/import-modules.nix nixpkgs.lib;
    mkHost = host:
      nixpkgs.lib.nixosSystem {
        specialArgs = { inherit importModules nix-packages; };
        modules = [
          ./configuration.nix
          host
          home-manager.nixosModules.home-manager
          { home-manager.extraSpecialArgs = { inherit importModules; }; }
          monique.nixosModules.default
          xremap.nixosModules.default
        ];
      };
  in {
    nixosConfigurations = {
      hasee = mkHost ./hosts/hasee;
      nixos-vm = mkHost ./hosts/nixos-vm;
    };
  };
}
