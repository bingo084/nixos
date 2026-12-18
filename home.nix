{ pkgs, ... }:

{
  imports = [ ./modules/home/fish.nix ];

  home.stateVersion = "26.11";

  home.packages = with pkgs; [
    tree
  ];
}
