# Shell chrome: panels, launcher, theme, wallpaper, OSD, idle, nightlight, control center.
{
  config,
  lib,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.noctalia;
  palette = lib.${namespace}.palette;
  wallpaper = config.${namespace}.user.wallpaper;
in
{
  config = lib.mkIf cfg.enable {
    programs.noctalia.settings = {
      shell = {
        polkit_agent = true;
        font_family = "Inter";
        corner_radius_scale = 0.6;
        # Bar panels dock near the click; launcher/session float centered.
        panel = {
          control_center_placement = "attached";
          wallpaper_placement = "attached";
          clipboard_placement = "attached";
          session_placement = "floating";
          launcher_placement = "floating";
          control_center_position = "auto";
          wallpaper_position = "auto";
          clipboard_position = "auto";
          session_position = "center";
          launcher_position = "center";
          open_near_click_control_center = true;
          open_near_click_wallpaper = true;
          open_near_click_clipboard = true;
          open_near_click_session = false;
          open_near_click_launcher = false;
        };
        # Simple launcher: search + apps only (no category chips). The panels
        # provider stays on, so the Wallhaven browser opens via /pan.
        launcher = {
          layout = "simple";
          categories = false;
          show_icons = true;
          compact = true;
          app_grid = false;
        };
        # Default single-row power menu (no grid); hide keybind badges.
        session = {
          grid = false;
          show_shortcuts = false;
        };
      };

      theme = {
        mode = "dark";
        source = "custom";
        custom_palette = "mine-whitesur";
      };

      wallpaper = {
        enabled = true;
        fill_mode = "crop";
        fill_color = palette.bg;
        default.path = wallpaper;
      };

      notification = {
        enable_daemon = true;
        background_opacity = 0.97;
        border = true;
        border_color = "outline_variant";
      };

      osd = {
        position = "top_right";
        background_opacity = 0.97;
      };

      # Idle: lock after 10m, screen off shortly after.
      idle.behavior = {
        lock = {
          timeout = 600;
          action = "lock";
          enabled = true;
        };
        "screen-off" = {
          timeout = 660;
          action = "screen_off";
          enabled = true;
        };
      };

      # Night light schedule needs coordinates (also used by weather if re-enabled).
      location.auto_locate = true;

      # Colour temperature (replaces gammastep). Bar widget toggles on/force.
      nightlight = {
        enabled = true;
        force = false;
        temperature_day = 6500;
        temperature_night = 3000;
      };

      # Widget clicks open only that tab (no sidebar of all CC sections).
      # Full Control Center (Home + sidebar) still available via control-center icon / dead-zone.
      control_center = {
        sidebar = "compact";
        sidebar_section = "none";
      };
    };
  };
}
