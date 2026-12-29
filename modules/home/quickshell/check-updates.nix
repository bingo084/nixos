{
  coreutils,
  flakeDir,
  host,
  jq,
  lib,
  nix,
  username,
  writeShellApplication,
}:
writeShellApplication {
  name = "check-updates";
  runtimeInputs = [ coreutils jq nix ];
  runtimeEnv = {
    inherit flakeDir host;
    inventory = /* nix */ ''
      c: let
        packages =
          c.environment.systemPackages
          ++ c.home-manager.users.${lib.strings.escapeNixIdentifier username}.home.packages
          ++ [ c.boot.kernelPackages.kernel ];
        info = p: let
          parsed = builtins.parseDrvName p.name;
        in {
          name = p.pname or parsed.name;
          version = p.version or parsed.version;
        };
      in map info packages
    '';
  };
  text = builtins.readFile ./check-updates.sh;
}
