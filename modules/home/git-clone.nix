{
  config,
  lib,
  pkgs,
  ...
}: let
  cloneRepos = pkgs.writeShellApplication {
    name = "clone-repos";
    runtimeInputs = [ pkgs.coreutils pkgs.git ];
    text = ''
      # shellcheck disable=SC2329
      clone() (
        target="$HOME/$1"
        if [[ -e "$target" || -L "$target" ]]; then
          exit 0
        fi

        # Only expose a completed checkout to subsequent runs.
        echo "Cloning $1..."
        parent=$(dirname -- "$target")
        mkdir -p -- "$parent" || exit 1
        tmp=$(mktemp -d "$parent/.clone.XXXXXXXX") || exit 1
        trap 'rm -rf -- "$tmp"' EXIT
        timeout 30s git clone -- "$2" "$tmp/repo" || exit 1
        mv -T --update=none-fail "$tmp/repo" "$target"
      )

      status=0
      ${lib.concatMapAttrsStringSep "\n" (path: url: ''
          clone ${lib.escapeShellArgs [ path url ]} || status=1
        '')
          config.home.gitClone}
      exit "$status"
    '';
  };
in {
  options.home.gitClone = lib.mkOption {
    type = lib.types.attrsOf lib.types.str;
    default = {};
    description = "Git URLs keyed by paths relative to the home directory. Existing paths are left untouched.";
  };

  config.home = {
    packages = [ cloneRepos ];

    activation.cloneRepositories =
      lib.hm.dag.entryAfter [
        "writeBoundary"
        "installPackages"
        "onFilesChange"
        "reloadSystemd"
      ] ''
        run ${lib.getExe cloneRepos} || echo "Some repositories failed to clone. Run clone-repos to retry." >&2
      '';
  };
}
