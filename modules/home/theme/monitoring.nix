# btop + fastfetch — palette-derived themes (package group: monitoring).
{
  config,
  lib,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.theme;
  palette = lib.${namespace}.palette;
  on = lib.${namespace}.packageGroupOn config.${namespace}.packages;
in
{
  config = lib.mkIf (cfg.enable && on "monitoring") {
    programs.btop = {
      enable = true;
      # Package comes from mine.packages.monitoring.
      package = null;
      settings = {
        color_theme = "mine-whitesur";
        theme_background = true;
      };
      themes.mine-whitesur = lib.${namespace}.mkBtopTheme palette;
    };

    programs.fastfetch = {
      enable = true;
      settings = {
        logo = {
          color = {
            "1" = palette.readGrey;
            "2" = palette.readCyan;
            "3" = palette.readMagenta;
          };
          padding.right = 2;
        };
        display = {
          separator = "  ";
          color = {
            keys = palette.readGrey;
            title = palette.readText;
            output = palette.readText;
            separator = palette.readMuted;
          };
        };
        modules = lib.${namespace}.fastfetchDefaultModules;
      };
    };
  };
}
