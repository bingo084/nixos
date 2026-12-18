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
      ---@diagnostic disable-next-line: unresolved-require
      require("session"):setup({ sync_yanked = true })
    '';

    keymap =
      let
        bind = on: run: desc: { inherit on run desc; };
      in
      {
        mgr.prepend_keymap = [
          (bind [ "c" "m" ] "plugin chmod" "Chmod on selected files")
          (bind "C" "plugin ouch" "Compress with ouch")
          (bind "R" "rename" "Rename a file or directory")
        ];

        tasks.prepend_keymap = [
          (bind "q" "close" "Close task manager")
          (bind [ "d" "d" ] "cancel" "Cancel the task")
        ];

        spot.prepend_keymap = [
          (bind "q" "close" "Close spot")
        ];

        cmp.prepend_keymap = [
          (bind "<C-e>" "close" "Cancel completion")
          (bind "<C-y>" "close --submit" "Submit the completion")
        ];

        help.prepend_keymap = [
          (bind "u" "arrow -5" "Move up 5 lines")
          (bind "d" "arrow 5" "Move down 5 lines")
          (bind "<C-u>" "arrow -5" "Move up 5 lines")
          (bind "<C-d>" "arrow 5" "Move down 5 lines")
          (bind "q" "close" "Close help")
        ];
      };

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
