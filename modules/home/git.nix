{ pkgs, ... }:

let
  catppuccin = pkgs.catppuccin.override { themeList = [ "delta" ]; };
in
{
  programs.git = {
    enable = true;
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
}
