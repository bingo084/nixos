{
  imports = [ ./bindings.nix ];

  programs.kitty = {
    enable = true;
    themeFile = "Catppuccin-Mocha";

    settings = {
      # Appearance
      background_blur = 64;
      background_opacity = 0.8;
      font_size = 13;

      # Cursor
      cursor = "#FAB387";
      cursor_shape = "beam";
      cursor_trail = 1;

      # Mouse and links
      copy_on_select = "clipboard";
      focus_follows_mouse = true;
      hyperlink_target_position = "tooltip";
      show_hyperlink_targets = "always";
      url_style = "straight";

      # Window layout
      enabled_layouts = "splits,stack";
      hide_window_decorations = "titlebar-only";
      window_padding_width = 4;

      # Tab bar
      tab_bar_edge = "top";
      tab_bar_style = "powerline";

      # Shell and scrollback
      notify_on_cmd_finish = "invisible";
      scrollback_pager_history_size = 2;
      watcher = "${./input_method.py}";

      # Remote control
      allow_remote_control = "socket-only";
      listen_on = "unix:$XDG_RUNTIME_DIR/kitty";
    };
  };
}
