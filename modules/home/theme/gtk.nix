# GTK/Qt and cursor — WhiteSur dark desktop shell.
{
  config,
  lib,
  pkgs,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.theme;
  cursor = lib.${namespace}.cursorTheme;

  gtkTheme = pkgs.whitesur-gtk-theme.override {
    colorVariants = [ "dark" ];
    opacityVariants = [ "normal" ];
  };

  gtkThemeConfig = {
    name = lib.${namespace}.gtkStormThemeName;
    package = gtkTheme;
  };
in
{
  config = lib.mkIf cfg.enable {
    home.pointerCursor = {
      enable = true;
      gtk.enable = true;
      x11.enable = true;
      name = cursor.name;
      package = pkgs.whitesur-cursors;
      size = cursor.size;
    };

    home.sessionVariables = {
      XCURSOR_THEME = cursor.name;
      XCURSOR_SIZE = toString cursor.size;
    };

    qt = {
      enable = true;
      platformTheme.name = "gtk3";
    };

    gtk = {
      enable = true;
      font = {
        name = "Inter";
        size = 11;
      };
      theme = gtkThemeConfig;
      iconTheme = {
        name = lib.${namespace}.numixSquareThemeName;
        package = pkgs.whitesur-icon-theme;
      };
      cursorTheme = {
        name = cursor.name;
        package = pkgs.whitesur-cursors;
        size = cursor.size;
      };
      gtk4.theme = gtkThemeConfig;
    };

    dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";
  };
}
