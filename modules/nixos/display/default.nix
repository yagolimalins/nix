#
# display — Umbriel + noctalia-greeter (greetd, portals, logind)
#
# Pairs with HM mine.umbriel + mine.noctalia. Not the file-manager "desktop" module.
#
{
  config,
  lib,
  pkgs,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.display;
  palette = lib.${namespace}.palette;
  cursor = lib.${namespace}.cursorTheme;
  strip = lib.removePrefix "#";
  greeterWallpaper = "${pkgs.nixos-artwork.wallpapers.nineish-dark-gray}/share/backgrounds/nixos/nix-wallpaper-nineish-dark-gray.png";
in
{
  options.${namespace}.display.enable =
    lib.mkEnableOption "Umbriel display stack (noctalia-greeter, portals, logind)";

  config = lib.mkIf cfg.enable {
    programs.umbriel.enable = true;

    # Lid policy left to Umbriel events; logind must not suspend on close.
    services.logind.settings.Login = {
      HandleLidSwitch = "ignore";
      HandleLidSwitchDocked = "ignore";
      HandlePowerKey = "suspend";
    };

    # VT palette uses the read layer so TTY recovery matches Kitty.
    console.colors = map strip [
      palette.bg
      palette.readRed
      palette.readGreen
      palette.readOrange
      palette.readBlue
      palette.readMagenta
      palette.readCyan
      palette.readText
      palette.readMuted
      palette.readRedBright
      palette.readGreenBright
      palette.readYellow
      palette.readBlueBright
      palette.readMagentaBright
      palette.readCyanBright
      palette.readText
    ];

    services.displayManager.noctalia-greeter = {
      enable = true;
      settings = {
        session.default = "Umbriel";
        # Match Umbriel host scales (1.0). Without this the greeter
        # auto-scales from EDID DPI and UI/cursor look oversized vs Noctalia.
        output.scale = 1.0;
        appearance = {
          scheme = "Synced";
          theme_mode = "dark";
          font_family = "Inter";
          corner_radius_scale = 0.6;
          hide_logo = true;
          scheme_selector_position = "hidden";
          palette = {
            primary = palette.accent;
            on_primary = palette.onAccent;
            secondary = palette.accent;
            on_secondary = palette.onAccent;
            tertiary = palette.purple;
            on_tertiary = "#ffffff";
            error = palette.urgent;
            on_error = "#ffffff";
            surface = palette.bg;
            on_surface = palette.text;
            surface_variant = palette.surface;
            on_surface_variant = palette.muted;
            outline = palette.border;
            shadow = palette.bg;
            hover = palette.accent;
            on_hover = palette.onAccent;
          };
          wallpaper = {
            path = greeterWallpaper;
            fill_color = palette.bg;
            fill_mode = "crop";
          };
          wallpapers."eDP-1" = {
            path = greeterWallpaper;
            fill_mode = "crop";
          };
        };
        cursor = {
          theme = cursor.name;
          size = cursor.size;
          path = pkgs.whitesur-cursors;
        };
        keyboard.layout = "br";
      };
    };

    # Umbriel NixOS module already sets portal defaults; keep gtk for Settings/FileChooser.
    xdg.portal = {
      enable = true;
      extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
      config.umbriel = {
        default = [
          "umbriel"
          "gtk"
        ];
        "org.freedesktop.impl.portal.Settings" = "gtk";
        "org.freedesktop.impl.portal.FileChooser" = "gtk";
      };
    };
  };
}
