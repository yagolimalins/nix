# Full-width bar layout and per-widget settings.
{
  config,
  lib,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.noctalia;
in
{
  config = lib.mkIf cfg.enable {
    programs.noctalia.settings = {
      # Full-width compact bar: workspaces + media on the left; loose icons on the right.
      bar.default = {
        margin_ends = 0;
        margin_edge = 0;
        reserve_space = true;
        thickness = 24;
        padding = 8;
        widget_spacing = 12;
        radius = 0;
        capsule = false;
        # Workspace pills still use this radius.
        capsule_radius = 8.0;
        # Left: workspaces → now-playing; center clock; right system icons.
        start = [
          "workspaces"
          "media"
        ];
        center = [ "clock" ];
        end = [
          "tray"
          "network"
          "bluetooth"
          "volume"
          "brightness"
          "nightlight"
          "caffeine"
          "sysmon"
          "battery"
          "notifications"
          "session"
        ];
      };

      widget = {
        # Unlabeled pills: occupancy and focus are color only.
        workspaces = {
          capsule = false;
          style = "regular";
          show_labels = false;
          label_source = "id";
          labels_only_when_occupied = true;
          hide_when_empty = false;
          show_tooltip = false;
          # Same size for active/inactive — only color marks focus.
          # Focused is the brightest pill so occupancy never outranks focus.
          active_pill_size = 1.0;
          inactive_pill_size = 1.0;
          focused_color = "on_surface";
          occupied_color = "on_surface_variant";
          empty_color = "outline_variant";
          change_color_on_hover = true;
        };

        clock = {
          format = "{:%H:%M}";
          tooltip_format = "{:%A, %d %B %Y}";
        };

        # Track + artist text; no album art; hide when no player.
        media = {
          album_art_only = false;
          hide_album_art = true;
          hide_when_no_media = true;
          hide_artist = false;
          max_length = 180;
        };

        network.show_label = false;

        bluetooth.hide_when_adapter_off = true;

        volume.show_label = false;

        brightness = {
          show_label = false;
          show_when_unavailable = true;
        };

        sysmon = {
          type = "sysmon";
          stat = "cpu_usage";
          visualization = "none";
          show_value = false;
          peek = true;
        };

        # Glyph only; reveal % on hover; hide when full on AC.
        battery = {
          show_label = false;
          peek = true;
          hide_when_full = true;
        };
      };
    };
  };
}
