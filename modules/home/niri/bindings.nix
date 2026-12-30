{
  lib,
  pkgs,
  ...
}: let
  playerctl = lib.getExe pkgs.playerctl;

  workspaceKeys = lib.mergeAttrsList (map (i: let
    n = toString i;
  in {
    "Mod+${n}".focus-workspace = i;
    "Mod+Shift+${n}".move-window-to-workspace = i;
    "Mod+Ctrl+${n}".move-column-to-workspace = i;
  }) (lib.range 1 9));

  withProps = props: action: lib.recursiveUpdate action { _props = props; };
  allowLocked = withProps { allow-when-locked = true; };
  cooldown = ms: withProps { cooldown-ms = ms; };
  noRepeat = withProps { repeat = false; };
  titled = title: withProps { hotkey-overlay-title = title; };
in {
  wayland.windowManager.niri.settings.binds =
    workspaceKeys
    // {
      "Mod+Shift+Slash".show-hotkey-overlay = {};

      "Mod+Return" = titled "Open Terminal: kitty" { spawn = [ "kitty" ]; };
      "Mod+Space" = titled "Open Launcher" { spawn = [ "qs" "ipc" "call" "launcher" "toggle" ]; };
      "Mod+B" = titled "Open Browser" { spawn-sh = "${lib.getExe' pkgs.gtk3 "gtk-launch"} \"$(xdg-settings get default-web-browser)\""; };
      "Mod+E" = titled "Open File Manager: nautilus" { spawn = [ "nautilus" ]; };
      "ALT+V" = titled "Clipboard History" { spawn = [ "qs" "ipc" "call" "launcher" "clipboard" ]; };

      "XF86AudioRaiseVolume" = allowLocked { spawn = [ "wpctl" "set-volume" "@DEFAULT_SINK@" "1%+" "-l" "1.0" ]; };
      "XF86AudioLowerVolume" = allowLocked { spawn = [ "wpctl" "set-volume" "@DEFAULT_SINK@" "1%-" ]; };
      "XF86AudioMute" = allowLocked { spawn = [ "wpctl" "set-mute" "@DEFAULT_SINK@" "toggle" ]; };
      "XF86AudioMicMute" = allowLocked { spawn = [ "wpctl" "set-mute" "@DEFAULT_SOURCE@" "toggle" ]; };

      "XF86AudioPlay" = allowLocked { spawn = [ playerctl "play-pause" ]; };
      "XF86AudioPause" = allowLocked { spawn = [ playerctl "pause" ]; };
      "XF86AudioStop" = allowLocked { spawn = [ playerctl "stop" ]; };
      "XF86AudioPrev" = allowLocked { spawn = [ playerctl "previous" ]; };
      "XF86AudioNext" = allowLocked { spawn = [ playerctl "next" ]; };

      "XF86MonBrightnessUp" = allowLocked { spawn = [ "brightnessctl" "-c" "backlight" "-e4" "-n2" "set" "1%+" ]; };
      "XF86MonBrightnessDown" = allowLocked { spawn = [ "brightnessctl" "-c" "backlight" "-e4" "-n2" "set" "1%-" ]; };

      "Mod+Escape" = noRepeat { toggle-overview = {}; };

      "Mod+Q" = noRepeat (titled "Kill Focused Window" { spawn-sh = "kill $(niri msg -j focused-window | jq .pid)"; });
      "Mod+Shift+Q" = noRepeat (titled "Force Kill Focused Window" { spawn-sh = "kill -9 $(niri msg -j focused-window | jq .pid)"; });
      "Mod+W" = noRepeat { close-window = {}; };

      "Mod+Up".focus-window-or-workspace-up = {};
      "Mod+Down".focus-window-or-workspace-down = {};
      "Mod+Left".focus-column-or-monitor-left = {};
      "Mod+Right".focus-column-or-monitor-right = {};
      "Mod+K".focus-window-or-workspace-up = {};
      "Mod+J".focus-window-or-workspace-down = {};
      "Mod+H".focus-column-or-monitor-left = {};
      "Mod+L".focus-column-or-monitor-right = {};

      "Mod+Shift+Tab".focus-column-left-or-last = {};
      "Mod+Tab".focus-column-right-or-first = {};

      "Mod+Shift+Up".move-window-up-or-to-workspace-up = {};
      "Mod+Shift+Down".move-window-down-or-to-workspace-down = {};
      "Mod+Shift+Left".consume-or-expel-window-left = {};
      "Mod+Shift+Right".consume-or-expel-window-right = {};
      "Mod+Shift+K".move-window-up-or-to-workspace-up = {};
      "Mod+Shift+J".move-window-down-or-to-workspace-down = {};
      "Mod+Shift+H".consume-or-expel-window-left = {};
      "Mod+Shift+L".consume-or-expel-window-right = {};

      "Mod+Comma".focus-column-first = {};
      "Mod+Period".focus-column-last = {};
      "Mod+Shift+Comma".move-column-to-first = {};
      "Mod+Shift+Period".move-column-to-last = {};

      "Mod+Ctrl+Up".move-column-to-workspace-up = {};
      "Mod+Ctrl+Down".move-column-to-workspace-down = {};
      "Mod+Ctrl+Left".move-column-left-or-to-monitor-left = {};
      "Mod+Ctrl+Right".move-column-right-or-to-monitor-right = {};
      "Mod+Ctrl+K".move-column-to-workspace-up = {};
      "Mod+Ctrl+J".move-column-to-workspace-down = {};
      "Mod+Ctrl+H".move-column-left-or-to-monitor-left = {};
      "Mod+Ctrl+L".move-column-right-or-to-monitor-right = {};

      "Mod+BracketLeft".focus-monitor-previous = {};
      "Mod+BracketRight".focus-monitor-next = {};

      # Mouse
      "Mod+WheelScrollDown" = cooldown 150 { focus-workspace-down = {}; };
      "Mod+WheelScrollUp" = cooldown 150 { focus-workspace-up = {}; };
      "Mod+Ctrl+WheelScrollDown" = cooldown 150 { move-column-to-workspace-down = {}; };
      "Mod+Ctrl+WheelScrollUp" = cooldown 150 { move-column-to-workspace-up = {}; };

      "Mod+WheelScrollRight".focus-column-right = {};
      "Mod+WheelScrollLeft".focus-column-left = {};
      "Mod+Ctrl+WheelScrollRight".move-column-right = {};
      "Mod+Ctrl+WheelScrollLeft".move-column-left = {};

      "Mod+Shift+WheelScrollDown".focus-column-right = {};
      "Mod+Shift+WheelScrollUp".focus-column-left = {};
      "Mod+Ctrl+Shift+WheelScrollDown".move-column-right = {};
      "Mod+Ctrl+Shift+WheelScrollUp".move-column-left = {};

      # Workspace
      "Mod+Ctrl+Shift+K".move-workspace-up = {};
      "Mod+Ctrl+Shift+J".move-workspace-down = {};
      "Mod+Ctrl+Shift+H".move-workspace-to-monitor-left = {};
      "Mod+Ctrl+Shift+L".move-workspace-to-monitor-right = {};

      "Mod+R".switch-preset-column-width = {};
      "Mod+Shift+R".switch-preset-column-width-back = {};
      "Mod+Ctrl+R".switch-preset-window-height = {};
      "Mod+Ctrl+Shift+R".switch-preset-window-height-back = {};

      "Mod+F".maximize-column = {};
      "Mod+Shift+F".maximize-window-to-edges = {};
      "Mod+Ctrl+F".fullscreen-window = {};

      "Mod+Ctrl+C".center-column = {};

      "Mod+Minus".set-column-width = "-1%";
      "Mod+Equal".set-column-width = "+1%";
      "Mod+Shift+Minus".set-window-height = "-1%";
      "Mod+Shift+Equal".set-window-height = "+1%";

      "Mod+Ctrl+Minus" = titled "Move Floating Window Left" { spawn-sh = "niri msg action move-floating-window -x -1%"; };
      "Mod+Ctrl+Equal" = titled "Move Floating Window Right" { spawn-sh = "niri msg action move-floating-window -x +1%"; };
      "Mod+Ctrl+Shift+Minus" = titled "Move Floating Window Up" { spawn-sh = "niri msg action move-floating-window -y -1%"; };
      "Mod+Ctrl+Shift+Equal" = titled "Move Floating Window Down" { spawn-sh = "niri msg action move-floating-window -y +1%"; };

      # Move the focused window between the floating and the tiling layout.
      "Mod+T".toggle-window-floating = {};
      "Mod+Shift+T".switch-focus-between-floating-and-tiling = {};

      "Mod+G".toggle-column-tabbed-display = {};

      # Screenshot
      "Print" = titled "Screenshot" { spawn = [ "mark-shot" ]; };
      "Mod+P" = titled "Screenshot" { spawn = [ "mark-shot" ]; };

      "Mod+Ctrl+Shift+Q".quit = {};
    };
}
