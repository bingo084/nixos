{
  programs.starship = {
    enable = true;
    presets = [ "nerd-font-symbols" ];

    settings = {
      add_newline = false;
      line_break.disabled = true;

      character = {
        success_symbol = "[>](bold green)";
        error_symbol = "[✗](bold red)";
      };

      directory = {
        truncation_length = 1;
        fish_style_pwd_dir_length = 1;
      };

      memory_usage = {
        disabled = false;
        threshold = 90;
      };

      sudo = {
        disabled = false;
        format = "[$symbol]($style)";
        symbol = " ";
        style = "bold red";
      };
    };
  };
}
