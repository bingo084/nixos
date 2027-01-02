{ pkgs, ... }: {
  home.gitClone.".config/nvim" = "https://github.com/bingo084/nvim-config.git";
  home.secretFiles.".wakatime.cfg" = ./wakatime.cfg.tmpl;

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    sideloadInitLua = true;
    extraWrapperArgs = [
      "--set"
      "VUE_LANGUAGE_SERVER_PATH"
      "${pkgs.vue-language-server}/lib/language-tools/packages/language-server"
    ];
    extraPackages = with pkgs; [
      # Search
      fd
      ripgrep
      # Tree-sitter
      gcc
      tree-sitter
      # Language servers
      bash-language-server
      copilot-language-server
      emmylua-ls
      fish-lsp
      gopls
      hyprls
      nixd
      postgres-language-server
      rust-analyzer
      tailwindcss-language-server
      tombi
      typescript-language-server
      vscode-langservers-extracted
      vue-language-server
      yaml-language-server
      # Formatters and linters
      alejandra
      gotools
      markdownlint-cli
      prettierd
      shfmt
      sql-formatter
      yamlfmt
      # Go
      gomodifytags
      # WakaTime
      wakatime-cli
    ];
  };
}
