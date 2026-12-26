{ pkgs, ... }: {
  home.gitClone.".config/nvim" = "https://github.com/bingo084/nvim-config.git";

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    sideloadInitLua = true;
    extraPackages = with pkgs; [
      # Search
      fd
      ripgrep
      # Tree-sitter
      gcc
      tree-sitter
      # Nix
      alejandra
      nixd
      # WakaTime
      wakatime-cli
    ];
  };
}
