#
# kitty — Terminal (WhiteSur dark palette)
#
{
  config,
  lib,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.kitty;
  palette = lib.${namespace}.palette;
in
{
  options.${namespace}.kitty.enable =
    lib.mkEnableOption "Kitty terminal (FiraCode Nerd Font, WhiteSur dark)";

  config = lib.mkIf cfg.enable {
    programs.kitty = {
      enable = true;
      font = {
        name = "FiraCode Nerd Font Mono";
        size = 14;
      };
      settings = {
        foreground = palette.text;
        background = palette.bg;
        selection_foreground = palette.text;
        selection_background = palette.selectionSolid;
        cursor = palette.readGrey;
        cursor_text_color = palette.bg;
        url_color = palette.readGrey;

        color0 = palette.bg;
        color8 = palette.muted;
        color1 = palette.readRed;
        color9 = palette.readRedBright;
        color2 = palette.ok;
        color10 = palette.readGreenBright;
        color3 = palette.warning;
        color11 = palette.yellow;
        color4 = palette.readBlue;
        color12 = palette.readBlueBright;
        color5 = palette.readMagenta;
        color13 = palette.readMagentaBright;
        color6 = palette.readCyan;
        color14 = palette.readCyanBright;
        color7 = palette.text;
        color15 = palette.text;

        window_padding_width = 8;

        # Wayland: reduce glyph flicker during open + resize.
        sync_to_monitor = "no";
        resize_debounce_time = 0;
        repaint_delay = 4;

        confirm_os_window_close = 0;
        enable_audio_bell = false;
        cursor_shape = "beam";
        cursor_blink_interval = "0.5";
        scrollback_lines = 10000;

        tab_bar_style = "powerline";
        tab_bar_background = palette.bg;
        tab_bar_margin_height = "0 0";
        active_tab_foreground = palette.bg;
        active_tab_background = palette.readGrey;
        active_tab_font_style = "bold";
        inactive_tab_foreground = palette.muted;
        inactive_tab_background = palette.surface;
      };
    };
  };
}
