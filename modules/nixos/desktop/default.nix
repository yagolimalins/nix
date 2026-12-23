#
# desktop — Session integration (not the WM; see display + umbriel)
#
# Power stats, GVFS/Thunar system bits, GNOME keyring (greetd unlock),
# dconf, archives, GParted.
#
{
  config,
  lib,
  pkgs,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.desktop;
  themeName = lib.${namespace}.gtkThemeName;
  iconName = lib.${namespace}.iconThemeName;
  cursor = lib.${namespace}.cursorTheme;
  gtkTheme = pkgs.whitesur-gtk-theme.override {
    colorVariants = [ "dark" ];
    opacityVariants = [ "normal" ];
    themeVariants = [ "grey" ];
  };
  iconTheme = pkgs.whitesur-icon-theme.override {
    themeVariants = [ "grey" ];
  };

  # pkexec clears the user GTK env — GParted would fall back to Adwaita light.
  gpartedThemed =
    let
      launch = pkgs.writeShellScriptBin "gparted" ''
        set -euo pipefail
        export GTK_THEME=${lib.escapeShellArg themeName}
        export GTK_ICON_THEME=${lib.escapeShellArg iconName}
        export XCURSOR_THEME=${lib.escapeShellArg cursor.name}
        export XCURSOR_SIZE=${toString cursor.size}
        export XDG_DATA_DIRS="${gtkTheme}/share:${iconTheme}/share''${XDG_DATA_DIRS:+:$XDG_DATA_DIRS}"
        if [ "$(id -u)" -ne 0 ]; then
          ${pkgs.xhost}/bin/xhost +SI:localuser:root >/dev/null 2>&1 || true
          self=$(${pkgs.coreutils}/bin/readlink -f "$0")
          exec ${lib.getExe' pkgs.polkit "pkexec"} env \
            DISPLAY="''${DISPLAY:-}" \
            WAYLAND_DISPLAY="''${WAYLAND_DISPLAY:-}" \
            XDG_RUNTIME_DIR="''${XDG_RUNTIME_DIR:-}" \
            XAUTHORITY="''${XAUTHORITY:-}" \
            GTK_THEME="$GTK_THEME" \
            GTK_ICON_THEME="$GTK_ICON_THEME" \
            XCURSOR_THEME="$XCURSOR_THEME" \
            XCURSOR_SIZE="$XCURSOR_SIZE" \
            XDG_DATA_DIRS="$XDG_DATA_DIRS" \
            "$self" "$@"
        fi
        exec ${lib.getExe pkgs.gparted} "$@"
      '';
    in
    pkgs.runCommand "gparted-themed" { } ''
        mkdir -p $out/bin $out/share/applications $out/share/icons
        cp ${lib.getExe launch} $out/bin/gparted
        chmod +x $out/bin/gparted
        substitute ${pkgs.gparted}/share/applications/gparted.desktop \
          $out/share/applications/gparted.desktop \
          --replace-fail '${lib.getExe pkgs.gparted}' $out/bin/gparted
        cp -r ${pkgs.gparted}/share/icons/hicolor $out/share/icons/
      '';
in
{
  options.${namespace}.desktop.enable =
    lib.mkEnableOption "desktop integration (upower, Thunar, keyring, dconf)";

  config = lib.mkIf cfg.enable {
    services.upower.enable = true;
    services.udisks2.enable = true; # automount removable drives
    services.gvfs.enable = true; # trash, MTP, network mounts for Thunar

    # At boot (before login), home-manager-<user>.service runs dconfSettings
    # without XDG_RUNTIME_DIR. dconf D-Bus-activates gvfsd on a temporary bus,
    # gvfsd-fuse falls back to ~/.gvfs, then segfaults when the bus closes —
    # leaving a dead FUSE mount ("Connection refused") that breaks Thunar.
    systemd.services = lib.mapAttrs' (
      user: _:
      lib.nameValuePair "home-manager-${user}" {
        environment = {
          GIO_USE_VFS = "local";
          GVFS_DISABLE_FUSE = "1";
        };
      }
    ) config.home-manager.users;

    services.gnome.gnome-keyring.enable = true;
    security.pam.services.greetd.enableGnomeKeyring = true;

    programs.dconf.enable = true; # GTK apps persist settings here
    programs.xfconf.enable = true; # Thunar sidebar prefs (hidden-bookmarks)

    programs.thunar = {
      enable = true;
      plugins = with pkgs; [
        thunar-volman
        thunar-archive-plugin
        thunar-media-tags-plugin
      ];
    };

    environment.systemPackages = with pkgs; [
      engrampa
      gpartedThemed
      zip
      unzip
      unrar
      # gvfsd-network spawns `wsdd` for Windows host discovery (wsdd://).
      wsdd
    ];
  };
}
