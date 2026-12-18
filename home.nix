{
  imports = [
    ./modules/home/fish.nix
    ./modules/home/starship.nix
  ];

  home.stateVersion = "26.11";

  home.sessionVariables.MANPAGER = "bat -plman";

  programs = {
    bat = {
      enable = true;
      config = {
        theme = "Catppuccin Frappe";
        style = "numbers,changes";
      };
    };

    eza = {
      enable = true;
      icons = "auto";
    };

    zoxide = {
      enable = true;
      options = [ "--cmd cd" ];
    };
  };
}
