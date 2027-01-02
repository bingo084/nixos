{ pkgs, ... }: let
  catppuccin = pkgs.catppuccin.override { themeList = [ "delta" ]; };
in {
  home.secretFiles.".config/gh/hosts.yml" = ./gh-hosts.yml.tmpl;

  programs.git = {
    enable = true;
    ignores = [ "nvim.log" ];
    includes = [ { path = "${catppuccin}/delta/catppuccin.gitconfig"; } ];
    settings = {
      user = {
        name = "bingo";
        email = "bingo084@outlook.com";
      };

      core.autocrlf = "input";
      diff.colorMoved = "default";
      init.defaultBranch = "main";
      merge.conflictStyle = "zdiff3";
      pull.rebase = true;
      rebase.autoStash = true;
      url."git@github.com:bingo084".pushInsteadOf = "https://github.com/bingo084";
    };
  };

  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options = {
      features = "catppuccin-frappe";
      navigate = true;
      tabs = 2;
      file-added-label = "";
      file-copied-label = "";
      file-modified-label = "";
      file-removed-label = "";
      file-renamed-label = "";
    };
  };

  programs.lazygit = {
    enable = true;
    # Keep the Fish wrapper that sets the terminal title.
    enableFishIntegration = false;
    settings = {
      gui = {
        expandFocusedSidePanel = true;
        nerdFontsVersion = "3";
        filterMode = "fuzzy";
      };
      git.diffRenderers = [ { command = "delta --paging=never"; } ];
      notARepository = "skip";
    };
  };
}
