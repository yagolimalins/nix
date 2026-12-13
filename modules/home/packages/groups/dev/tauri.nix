# Package group: tauri.
{
  config,
  lib,
  pkgs,
  namespace,
  ...
}:

let
  on = lib.${namespace}.packageGroupOn config.${namespace}.packages;
in
{
  config = lib.mkIf (on "tauri") {
    # Native libs stay on PKG_CONFIG_PATH / LD_LIBRARY_PATH only —
    # putting librsvg in home.packages conflicts with gdk-pixbuf's loaders.cache.
    home.packages = [
      pkgs.cargo-tauri
      pkgs.xdotool
      pkgs.gsettings-desktop-schemas
    ];

    # DMABUF workaround for NVIDIA blank WebKit windows only.
    # Do NOT set WEBKIT_DISABLE_COMPOSITING_MODE — breaks CSS scale on Intel/Wayland.
    home.sessionVariables.WEBKIT_DISABLE_DMABUF_RENDERER = "1";
  };
}
