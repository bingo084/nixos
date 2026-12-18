{ pkgs, ... }:

{
  programs.yazi = {
    enable = true;
    shellWrapperName = "fm";
    plugins = {
      full-border = {
        package = pkgs.yaziPlugins.full-border;
        setup = true;
      };
      git = {
        package = pkgs.yaziPlugins.git;
        setup = true;
      };
      starship = {
        package = pkgs.yaziPlugins.starship;
        setup = true;
      };
    };

    initLua = /* lua */ ''
      require("session"):setup({ sync_yanked = true })
    '';

    settings = {
      plugin.prepend_fetchers = [
        {
          url = "*";
          run = "git";
          group = "git";
        }
        {
          url = "*/";
          run = "git";
          group = "git";
        }
      ];
      mgr = {
        ratio = [
          1
          2
          3
        ];
        sort_by = "natural";
      };
      preview = {
        max_width = 1200;
        max_height = 1800;
      };
    };
  };
}
