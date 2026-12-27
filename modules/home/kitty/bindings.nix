{
  programs.kitty.extraConfig = /* kitty */ ''
    # Clipboard
    map cmd+c copy_selection_or_last_command_output
    map cmd+v paste_from_clipboard

    # Scrollback
    action_alias kitty_scrollback_nvim kitten ~/.local/share/nvim/lazy/kitty-scrollback.nvim/python/kitty_scrollback_nvim.py
    map kitty_mod+g kitty_scrollback_nvim --config ksb_builtin_last_cmd_output
    map kitty_mod+h kitty_scrollback_nvim
    mouse_map ctrl+shift+right press ungrabbed combine : mouse_select_command_output : kitty_scrollback_nvim --config ksb_builtin_last_visited_cmd_output

    # Scrolling
    map kitty_mod+d scroll_page_down
    map kitty_mod+n scroll_line_down
    map kitty_mod+p scroll_line_up
    map kitty_mod+u scroll_page_up

    # Splits and layout
    map kitty_mod+enter launch --cwd=current --location=split
    map kitty_mod+f toggle_layout stack
    map kitty_mod+s launch --cwd=current --location=hsplit
    map kitty_mod+v launch --cwd=current --location=vsplit

    # Resize (relative_resize.py is installed by backend-kitty)
    map --new-mode resize alt+r
    map alt+r combine : push_keyboard_mode resize : kitten notify "Window Resize mode" Use { h, j, k, l } to resize, = to reset, <ESC> to exit.
    map --mode resize h kitten relative_resize.py left 1
    map --mode resize j kitten relative_resize.py down 1
    map --mode resize k kitten relative_resize.py up 1
    map --mode resize l kitten relative_resize.py right 1
    map --mode resize = resize_window reset
    map --mode resize esc combine : pop_keyboard_mode : kitten notify "Window Resize mode" Exit window resize mode.
    map --when-focus-on var:IS_NVIM alt+r

    # Navigation
    map alt+h kitten ${./navigate_or_split.py} left
    map alt+j kitten ${./navigate_or_split.py} bottom
    map alt+k kitten ${./navigate_or_split.py} top
    map alt+l kitten ${./navigate_or_split.py} right
    map --when-focus-on var:IS_NVIM alt+h
    map --when-focus-on var:IS_NVIM alt+j
    map --when-focus-on var:IS_NVIM alt+k
    map --when-focus-on var:IS_NVIM alt+l

    # Move and close
    map alt+shift+h move_window left
    map alt+shift+j move_window down
    map alt+shift+k move_window up
    map alt+shift+l move_window right
    map alt+w close_window_with_confirmation ignore-shell
    map --when-focus-on var:IS_NVIM alt+shift+h
    map --when-focus-on var:IS_NVIM alt+shift+j
    map --when-focus-on var:IS_NVIM alt+shift+k
    map --when-focus-on var:IS_NVIM alt+shift+l
    map --when-focus-on var:IS_NVIM alt+w

    # Tabs
    map ctrl+' next_tab
    map ctrl+; previous_tab

    # Codex
    map ctrl+. kitten ${./codex_toggle.py}
    map --when-focus-on var:IS_NVIM ctrl+.
  '';
}
