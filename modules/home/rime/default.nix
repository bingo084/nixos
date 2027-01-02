{ pkgs, ... }: {
  xdg.dataFile = {
    "fcitx5/rime" = {
      recursive = true;
      source = pkgs.cheese-tiger;
    };
    "fcitx5/rime/custom_phrase.txt".source = ./custom_phrase.txt;
    "fcitx5/rime/default.custom.yaml".source = ./default.custom.yaml;
    "fcitx5/rime/tiger_sentence.custom.yaml".source = ./tiger_sentence.custom.yaml;
  };
}
