{
  description = "Bingo's NixOS configuration";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  outputs = {
    nixpkgs,
    home-manager,
    ...
  }: {
    nixosConfigurations.nixos-vm = nixpkgs.lib.nixosSystem {
      modules = [
        ./configuration.nix
        ./vm.nix
        home-manager.nixosModules.home-manager
      ];
    };
  };
}
