#
# xdg — Mime defaults, XDG user dirs, HM force-overwrite for managed files
#
# Kept out of homes/common.nix so that file stays an enable-list like
# systems/common.nix.
#
{
  config,
  lib,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.xdg;

  vlcMimeTypes = [
    "application/ogg"
    "audio/flac"
    "audio/mpeg"
    "audio/ogg"
    "audio/x-flac"
    "video/mp4"
    "video/mpeg"
    "video/webm"
    "video/x-matroska"
    "video/x-msvideo"
  ];

  # Stub overrides in ~/.local/share/applications (wins over system/profile).
  hideFromLauncher =
    ids:
    lib.listToAttrs (
      map (id: {
        name = id;
        value = {
          name = id;
          noDisplay = true;
          exec = "true";
        };
      }) ids
    );
in
{
  options.${namespace}.xdg.enable = lib.mkEnableOption "XDG dirs, mime defaults, and HM force flags";

  config = lib.mkIf cfg.enable {
    home.sessionVariables = {
      BROWSER = "librewolf";
      TERMINAL = "kitty";
      EDITOR = "hx";
    };

    xdg.mimeApps = {
      enable = true;
      defaultApplications = {
        "text/html" = [ "librewolf.desktop" ];
        "application/xhtml+xml" = [ "librewolf.desktop" ];
        "x-scheme-handler/http" = [ "librewolf.desktop" ];
        "x-scheme-handler/https" = [ "librewolf.desktop" ];
        "inode/directory" = [ "thunar.desktop" ];
        "application/pdf" = [ "org.pwmt.zathura-pdf-mupdf.desktop" ];
        "image/jpeg" = [ "org.xfce.ristretto.desktop" ];
        "image/png" = [ "org.xfce.ristretto.desktop" ];
        "image/webp" = [ "org.xfce.ristretto.desktop" ];
        "x-scheme-handler/mailto" = [ "thunderbird.desktop" ];
      }
      // lib.genAttrs vlcMimeTypes (_: [ "vlc.desktop" ]);
    };

    # CLI/demos/helpers that clutter the launcher — keep Spotify, etc.
    xdg.desktopEntries = hideFromLauncher [
      "btop"
      "bottom"
      "nvim"
      "yazi"
      "Helix"
      "dev.zellij.Zellij"
      "org.gtk.Demo4"
      "org.gtk.WidgetFactory4"
      "org.gtk.PrintEditor4"
      "org.gtk.gtk4.NodeEditor"
      "org.gtk.Shaper"
      "org.fcitx.Fcitx5"
      "org.fcitx.fcitx5-migrator"
      "fcitx5-configtool"
      "kbd-layout-viewer5"
      "carla-control"
      "cups"
      "nm-connection-editor"
      "thunar-settings"
      "thunar-volman-settings"
      "thunar-bulk-rename"
      "nixos-manual"
      "dev.noctalia.Noctalia"
      "lsp-plugins"
      "input-remapper-gtk"
      "org.gnome.seahorse.Application"
      "com.saivert.pwvucontrol"
      "org.rncbc.qpwgraph"
    ];

    home.file = {
      "Desktop/.keep".text = "";
      "Development/.keep".text = "";
      "Documents/.keep".text = "";
      "Downloads/.keep".text = "";
      "Music/.keep".text = "";
      "Pictures/Screenshots/.keep".text = "";
      "Public/.keep".text = "";
      "Templates/.keep".text = "";
      "Videos/.keep".text = "";
    };

    # HM owns these; avoid races with other generators.
    xdg.configFile."gtk-3.0/settings.ini".force = true;
    xdg.configFile."gtk-4.0/settings.ini".force = true;
    xdg.configFile."mimeapps.list".force = true;
    xdg.dataFile."applications/mimeapps.list".force = true;
  };
}
