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
      system: let
        c = system.config;
        packages =
          c.environment.systemPackages
          ++ c.home-manager.users.${lib.strings.escapeNixIdentifier username}.home.packages
          ++ [
            c.boot.kernelPackages.kernel
            # HiTahoe 引用的图标和 Rime 数据都不在顶层包列表中。
            system.pkgs.mactahoe-icon-theme
            system.pkgs.cheese-tiger
          ];
        info = p: let
          parsed = builtins.parseDrvName p.name;
        in {
          name = p.pname or parsed.name;
          version = p.version or parsed.version;
          changelog = p.meta.changelog or null;
          homepage = p.meta.homepage or null;
        };
      in map info packages
    '';
  };
  text = builtins.readFile ./check-updates.sh;
}
