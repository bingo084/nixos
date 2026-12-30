lib: dir: let
  isModule = name: type:
    (type == "regular" && lib.hasSuffix ".nix" name)
    || (type == "directory" && builtins.pathExists (dir + "/${name}/default.nix"));
  modules = lib.filterAttrs isModule (builtins.readDir dir);
in
  lib.mapAttrsToList (name: _: dir + "/${name}") modules
