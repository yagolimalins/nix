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
      # Full-width bar: workspaces + media on the left; system cluster on the right.
      bar.default = {
        margin_ends = 0;
        margin_edge = 0;
        reserve_space = true;
        thickness = 32;
        padding = 12;
        widget_spacing = 8;
        radius = 0;
        capsule = true;
        capsule_fill = "surface_container";
        capsule_opacity = 0.9;
        capsule_padding = 8;
        capsule_radius = 8.0;
        # Left: workspaces → now-playing; center clock; right system cluster.
        # Brightness cluster: volume → brightness → nightlight → caffeine.
        start = [
          "workspaces"
          "media"
        ];
        center = [ "clock" ];
        end = [
          "tray"
          "group:net"
          "group:audio"
          "group:metrics"
          "notifications"
          "session"
        ];
        capsule_group = [
          {
            id = "net";
            members = [
              "network"
              "bluetooth"
            ];
          }
          {
            id = "audio";
            members = [
              "volume"
              "brightness"
              "nightlight"
              "caffeine"
            ];
          }
          {
            id = "metrics";
            members = [
              "sysmon"
              "battery"
            ];
          }
        ];
      };

      widget = {
        # Pills without outer capsule — contrast with the right-side clusters.
        # Dynamic inventory: hide empties; labels only when occupied/active.
        workspaces = {
          capsule = false;
          style = "regular";
          label_source = "id";
          labels_only_when_occupied = true;
          hide_when_empty = false;
          show_tooltip = false;
          # Same size for active/inactive — only color marks focus.
          active_pill_size = 1.0;
          inactive_pill_size = 1.0;
          focused_color = "primary";
          occupied_color = "secondary";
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
