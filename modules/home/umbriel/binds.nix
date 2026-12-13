# Umbriel keybinds (apps, session, focus, workspaces, media/brightness).
{
  config,
  lib,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.umbriel;
in
{
  config = lib.mkIf cfg.enable {
    programs.umbriel.settings.keybinds = {
      # Applications
      "Mod+Return" = {
        action = "spawn kitty";
        repeat = false;
      };
      "Mod+Q" = {
        action = "window-close";
        repeat = false;
      };
      "Mod+Space" = "spawn noctalia msg panel-toggle launcher";
      "Mod+S" = "spawn noctalia msg screenshot-annotate";
      "Mod+Shift+S" = "spawn noctalia msg screenshot";
      "Mod+Slash" = {
        action = "cheatsheet-toggle";
        repeat = false;
      };

      # Session
      "Mod+L" = {
        action = "spawn loginctl lock-session";
        repeat = false;
      };
      "Mod+Escape" = "spawn noctalia msg panel-toggle session";

      # Window state
      "Mod+F" = {
        action = "window-toggle-fullscreen";
        repeat = false;
      };
      "Mod+V" = {
        action = "window-toggle-floating";
        repeat = false;
      };
      "Mod+P" = {
        action = "window-toggle-pinned";
        repeat = false;
      };
      "Mod+J" = "layout-toggle-split";

      # Focus (arrows — Mod+L is lock)
      "Mod+Left" = "window-focus-left";
      "Mod+Right" = "window-focus-right";
      "Mod+Up" = "window-focus-up";
      "Mod+Down" = "window-focus-down";

      # Resize
      "Mod+Shift+Left" = "window-modify-primary-extent -0.05";
      "Mod+Shift+Right" = "window-modify-primary-extent +0.05";
      "Mod+Shift+Up" = "window-modify-secondary-extent -0.05";
      "Mod+Shift+Down" = "window-modify-secondary-extent +0.05";

      # Workspaces 1–10 (Mod+0 → 10)
      "Mod+1" = "workspace-switch 1";
      "Mod+2" = "workspace-switch 2";
      "Mod+3" = "workspace-switch 3";
      "Mod+4" = "workspace-switch 4";
      "Mod+5" = "workspace-switch 5";
      "Mod+6" = "workspace-switch 6";
      "Mod+7" = "workspace-switch 7";
      "Mod+8" = "workspace-switch 8";
      "Mod+9" = "workspace-switch 9";
      "Mod+0" = "workspace-switch 10";

      "Mod+Shift+1" = "window-move-to-workspace 1";
      "Mod+Shift+2" = "window-move-to-workspace 2";
      "Mod+Shift+3" = "window-move-to-workspace 3";
      "Mod+Shift+4" = "window-move-to-workspace 4";
      "Mod+Shift+5" = "window-move-to-workspace 5";
      "Mod+Shift+6" = "window-move-to-workspace 6";
      "Mod+Shift+7" = "window-move-to-workspace 7";
      "Mod+Shift+8" = "window-move-to-workspace 8";
      "Mod+Shift+9" = "window-move-to-workspace 9";
      "Mod+Shift+0" = "window-move-to-workspace 10";

      # Media / volume / brightness via Noctalia OSD
      "Mod+bracketleft" = {
        action = "spawn noctalia msg volume-up";
        allow_when_locked = true;
      };
      "Mod+bracketright" = {
        action = "spawn noctalia msg volume-down";
        allow_when_locked = true;
      };
      "Mod+semicolon" = {
        action = "spawn noctalia msg media toggle";
        allow_when_locked = true;
        repeat = false;
      };
      "Mod+period" = {
        action = "spawn noctalia msg media next";
        allow_when_locked = true;
      };
      "Mod+comma" = {
        action = "spawn noctalia msg media previous";
        allow_when_locked = true;
      };
      "XF86AudioRaiseVolume" = {
        action = "spawn noctalia msg volume-up";
        allow_when_locked = true;
      };
      "XF86AudioLowerVolume" = {
        action = "spawn noctalia msg volume-down";
        allow_when_locked = true;
      };
      "XF86AudioMute" = {
        action = "spawn noctalia msg volume-mute";
        allow_when_locked = true;
        repeat = false;
      };
      "XF86AudioMicMute" = {
        action = "spawn wpctl set-mute @DEFAULT_SOURCE@ toggle";
        allow_when_locked = true;
        repeat = false;
      };
      "XF86AudioPlay" = {
        action = "spawn noctalia msg media toggle";
        allow_when_locked = true;
        repeat = false;
      };
      "XF86AudioNext" = {
        action = "spawn noctalia msg media next";
        allow_when_locked = true;
      };
      "XF86AudioPrev" = {
        action = "spawn noctalia msg media previous";
        allow_when_locked = true;
      };
      "XF86MonBrightnessUp" = {
        action = "spawn noctalia msg brightness-up";
        allow_when_locked = true;
      };
      "XF86MonBrightnessDown" = {
        action = "spawn noctalia msg brightness-down";
        allow_when_locked = true;
      };
      "XF86KbdBrightnessUp" = {
        action = "spawn brightnessctl -d '*::kbd_backlight' s 10%+";
        allow_when_locked = true;
      };
      "XF86KbdBrightnessDown" = {
        action = "spawn brightnessctl -d '*::kbd_backlight' s 10%-";
        allow_when_locked = true;
      };
    };
  };
}
