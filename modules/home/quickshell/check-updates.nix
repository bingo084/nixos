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
        hm = c.home-manager.users.${lib.strings.escapeNixIdentifier username};
        inherit (system.pkgs.lib) optional optionals;
        inherit (hm.programs) neovim yazi;
        input = hm.i18n.inputMethod;
        packages =
          c.environment.systemPackages
          ++ c.fonts.packages
          ++ hm.home.packages
          ++ optionals neovim.enable neovim.extraPackages
          ++ optionals yazi.enable (
            yazi.extraPackages
            ++ map (plugin: plugin.package or plugin) (builtins.attrValues yazi.plugins)
          )
          ++ optionals input.enable input.fcitx5.addons
          ++ optional c.services.greetd.enable c.services.greetd.package
          ++ optional hm.services.udiskie.enable hm.services.udiskie.package
          ++ [
            c.boot.kernelPackages.kernel
            # update 脚本内部使用的升级和预览工具。
            system.pkgs.nh
            system.pkgs.dix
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
