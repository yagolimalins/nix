#
# umbriel — Compositor (pairs with NixOS mine.display)
#
# Outputs: osConfig.mine.host.outputs. Shell: mine.noctalia (autostart).
# Extra session commands: mine.umbriel.extraAutostart + host.sessionAutostart.
#
{
  config,
  lib,
  pkgs,
  osConfig,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.umbriel;
  hostCfg = osConfig.${namespace}.host;
  palette = lib.${namespace}.palette;

  # Append alpha channel for Umbriel #RRGGBBAA colors.
  withAlpha = color: alpha: "${color}${alpha}";
in
{
  imports = [
    ./binds.nix
    ./window-rules.nix
  ];

  options.${namespace}.umbriel = {
    enable = lib.mkEnableOption "Umbriel compositor config (outputs, keybinds, session bootstrap)";

    extraAutostart = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Extra general.autostart commands contributed by other HM modules.";
    };
  };

  config = lib.mkIf cfg.enable {
    # Keyboard backlight binds only — media/brightness OSD via Noctalia.
    home.packages = [ pkgs.brightnessctl ];

    home.sessionVariables = {
      QT_IM_MODULE = "fcitx";
      XMODIFIERS = "@im=fcitx";
      GDK_BACKEND = "wayland,x11,*";
      QT_QPA_PLATFORM = "wayland;xcb";
      MOZ_ENABLE_WAYLAND = "1";
      PRISMA_SCHEMA_ENGINE_BINARY = "${pkgs.prisma-engines}/bin/schema-engine";
      XDG_CURRENT_DESKTOP = "umbriel";
    };

    programs.umbriel = {
      enable = true;
      settings = {
        general = {
          autostart = [
            "noctalia"
            "fcitx5 -d"
          ]
          ++ cfg.extraAutostart
          ++ hostCfg.sessionAutostart;
          mod_key = "Super";
          show_cheatsheet = false;
        };

        events = {
          lid_close = "umbriel msg output-disable eDP-1";
          lid_open = "umbriel msg output-enable eDP-1";
        };

        output = hostCfg.outputs;

        appearance = {
          blur.radius = 3;
        };

        # Tokyo Night Storm borders / chrome (same palette as mine.theme).
        colors = {
          background = withAlpha palette.bg "ff";
          text_primary = withAlpha palette.text "ff";
          text_muted = withAlpha palette.muted "ff";
          accent_primary = withAlpha palette.accent "ff";
          accent_secondary = withAlpha palette.cyan "ff";
          warning = withAlpha palette.warning "ff";
          error = withAlpha palette.urgent "ff";
          backdrop = withAlpha palette.bg "ff";
          border = {
            focused = withAlpha palette.accent "ff";
            unfocused = withAlpha palette.border "ff";
          };
        };

        input = {
          keyboard = {
            layout = "br";
            numlock_toggle = true;
          };
          focus.follows_mouse = "sloppy";
          touchpad = {
            natural_scroll = true;
            tap = true;
          };
        };

        layout = {
          mode = "dwindle";
          gap = 4;
        };

        # Horizontal workspace_axis (per output) + slide = left/right swipe animation.
        animation.workspaces = {
          style = "slide";
          enabled = true;
        };
      };
    };
  };
}
