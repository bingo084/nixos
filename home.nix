{
  imports = [ ./modules/home/fish.nix ];

  home.stateVersion = "26.11";

  programs.eza = {
    enable = true;
    icons = "auto";
  };

  programs.zoxide = {
    enable = true;
    options = [ "--cmd cd" ];
  };

  programs.bat = {
    enable = true;
    config = {
      theme = "Catppuccin Frappe";
      style = "numbers,changes";
    };
  };

  home.sessionVariables.MANPAGER = "bat -plman";
}
