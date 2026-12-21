{ pkgs, ... }: {
  xdg.dataFile = {
    "fcitx5/rime" = {
      recursive = true;
      source = pkgs.callPackage ./tiger-sentence.nix {};
    };
    "fcitx5/rime/default.custom.yaml".source = ./default.custom.yaml;
    "fcitx5/rime/tiger_sentence.custom.yaml".source = ./tiger_sentence.custom.yaml;
  };
}
