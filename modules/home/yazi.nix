{ pkgs, ... }:

{
  programs.yazi = {
    enable = true;
    shellWrapperName = "fm";
    extraPackages = [ pkgs.ouch ];

    plugins = {
      chmod = pkgs.yaziPlugins.chmod;
      full-border = {
        package = pkgs.yaziPlugins.full-border;
        setup = true;
      };
      git = {
        package = pkgs.yaziPlugins.git;
        setup = true;
      };
      ouch = pkgs.yaziPlugins.ouch;
      starship = {
        package = pkgs.yaziPlugins.starship;
        setup = true;
      };
    };

    initLua = /* lua */ ''
      require("session"):setup({ sync_yanked = true })
    '';

    keymap.mgr.prepend_keymap = [
      {
        on = [
          "c"
          "m"
        ];
        run = "plugin chmod";
        desc = "Chmod on selected files";
      }
      {
        on = "C";
        run = "plugin ouch";
        desc = "Compress with ouch";
      }
      {
        on = "R";
        run = "rename";
        desc = "Rename a file or directory";
      }
    ];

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
