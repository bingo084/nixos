{
  programs.fish = {
    enable = true;
    interactiveShellInit = "set -g fish_greeting";
    binds.tab.command = "complete-and-search";

    shellAbbrs = {
      v = "nvim";
      cat = "bat";
      lg = "lazygit";

      sc = "systemctl cat";
      suc = "systemctl --user cat";
      jf = "journalctl -f";
      juf = "journalctl -f --user-unit";
    };

    functions.lazygit = {
      description = "Open Lazygit with the repository name in the terminal title";
      wraps = "lazygit";
      body = /* fish */ ''
        set -l args $argv
        if isatty stdout; and argparse --move-unknown p/path= -- $argv 2>/dev/null
            set -q _flag_path; or set _flag_path $PWD
            set -l root (command git -C "$_flag_path" rev-parse --show-toplevel 2>/dev/null)
            test -n "$root"; or set root "$_flag_path"

            set -l name (path basename -- "$root" | string replace -ra '[[:cntrl:]]' "")
            printf '\e]2;lazygit | %s\a' "$name"
        end
        command lazygit $args
      '';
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
