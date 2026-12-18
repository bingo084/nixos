{
  programs.fish = {
    enable = true;
    interactiveShellInit = "set -g fish_greeting";
    binds.tab.command = "complete-and-search";

    shellAbbrs = {
      v = "nvim";
      sc = "systemctl cat";
      suc = "systemctl --user cat";
      jf = "journalctl -f";
      juf = "journalctl -f --user-unit";
    };
  };
}
