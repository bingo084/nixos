{
  programs.fish = {
    enable = true;
    interactiveShellInit = "set -g fish_greeting";
    binds.tab.command = "complete-and-search";

    shellAbbrs = {
      v = "nvim";
      cat = "bat";

      sc = "systemctl cat";
      suc = "systemctl --user cat";
      jf = "journalctl -f";
      juf = "journalctl -f --user-unit";
    };

    functions.mkcd = {
      description = "Create a directory and enter it";
      body = /* fish */ ''
        if test (count $argv) -ne 1
            printf 'Usage: mkcd DIRECTORY\n' >&2
            return 2
        end
        command mkdir -p -- "$argv[1]"
        and builtin cd -- "$argv[1]"
      '';
    };
  };
}
