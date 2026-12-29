{
  description = "Bingo's NixOS configuration";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    nix-packages = {
      url = "github:bingo084/nix-packages";
      flake = false;
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  outputs = {
    nixpkgs,
    nix-packages,
    home-manager,
    ...
  }: {
    nixosConfigurations.nixos-vm = nixpkgs.lib.nixosSystem {
      specialArgs = { inherit nix-packages; };
      modules = [
        ./configuration.nix
        ./vm.nix
        home-manager.nixosModules.home-manager
      ];
    };
  };
}
