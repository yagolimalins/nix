# Shared libs / path helpers for packages/groups/dev/* (not a HM module).
{ pkgs, lib, config }:

rec {
  # zlib (and some others) put .pc files in share/pkgconfig, not lib/pkgconfig.
  mkPkgConfigPath =
    packages:
    lib.concatStringsSep ":" (
      lib.filter (p: p != "") [
        (lib.makeSearchPath "lib/pkgconfig" packages)
        (lib.makeSearchPath "share/pkgconfig" packages)
      ]
    );

  waylandLibs = [
    pkgs.wayland
    pkgs.libxkbcommon
    pkgs.vulkan-loader
    pkgs.libGL
  ];

  rustNativeLibs = waylandLibs ++ [
    pkgs.alsa-lib
    pkgs.udev
  ];

  rustNativePkgConfig = [
    pkgs.wayland.dev
    pkgs.libxkbcommon.dev
    pkgs.vulkan-loader.dev
    pkgs.alsa-lib.dev
    pkgs.udev.dev
  ];

  # Shared wry/tao stack (Dioxus desktop + Tauri).
  wryDesktopLibs = [
    pkgs.webkitgtk_4_1
    pkgs.gtk3
    pkgs.libayatana-appindicator
    pkgs.zlib
    pkgs.xdotool # libxdo — dioxus-desktop / muda link -lxdo
  ];

  # gtk3's .pc files pull zlib/atk/epoxy/etc. — without these, gdk-sys fails.
  wryDesktopPkgConfig = [
    pkgs.webkitgtk_4_1.dev
    pkgs.gtk3.dev
    pkgs.zlib.dev
    pkgs.atk.dev
    pkgs.libepoxy.dev
    pkgs.libffi.dev
    pkgs.pcre2.dev
    pkgs.xdotool
  ];

  # Tauri v2 Linux extras beyond the wry stack (see tauri.app prerequisites).
  tauriLibs = wryDesktopLibs ++ [
    pkgs.librsvg
    pkgs.xdotool
    pkgs.libsoup_3
    pkgs.glib-networking
    pkgs.dbus
  ];

  tauriPkgConfig = wryDesktopPkgConfig ++ [
    pkgs.librsvg.dev
    pkgs.libsoup_3.dev
    pkgs.dbus.dev
  ];

  gtkLibs = [
    pkgs.gtk4
    pkgs.libadwaita
    pkgs.glib
    pkgs.cairo
    pkgs.pango
    pkgs.gdk-pixbuf
    pkgs.graphene
    pkgs.harfbuzz
  ];

  gtkPkgConfig = [
    pkgs.gtk4.dev
    pkgs.libadwaita.dev
    pkgs.glib.dev
    pkgs.cairo.dev
    pkgs.pango.dev
    pkgs.gdk-pixbuf.dev
    pkgs.graphene.dev
    pkgs.harfbuzz.dev
    pkgs.vulkan-loader.dev
  ];

  # WebKitGTK on NixOS needs TLS GIO modules (https://github.com/tauri-apps/tauri/issues/7354).
  # Use GIO_EXTRA_MODULES — GIO_MODULE_DIR replaces the built-in module dir and
  # breaks gvfs (Thunar trash/network; stale ~/.gvfs → "Connection refused").
  # Include gvfs+dconf so this does not clobber the NixOS session value.
  webkitGtkSessionVars = {
    GIO_EXTRA_MODULES = lib.makeSearchPath "lib/gio/modules" [
      pkgs.glib-networking
      pkgs.gvfs
      pkgs.dconf.lib
    ];
    # Flatpak exports are not on the default search path, so the launcher
    # never sees user-installed apps or their icons. Nonexistent dirs are ignored.
    XDG_DATA_DIRS = lib.concatStringsSep ":" [
      "${config.home.homeDirectory}/.local/share/flatpak/exports/share"
      "/var/lib/flatpak/exports/share"
      "${pkgs.gsettings-desktop-schemas}/share/gsettings-schemas/${pkgs.gsettings-desktop-schemas.name}"
      "${pkgs.gtk3}/share/gsettings-schemas/${pkgs.gtk3.name}"
      "${config.home.profileDirectory}/share"
      "/etc/profiles/per-user/${config.home.username}/share"
      "/nix/var/nix/profiles/default/share"
      "/run/current-system/sw/share"
    ];
  };
}
