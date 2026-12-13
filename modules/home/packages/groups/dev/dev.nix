# Dev package groups orchestrator — language/tool files + shared session env.
# Named dev.nix (not default.nix): Snowfall recursively loads every
# modules/home/**/default.nix as its own HM module.
{
  config,
  lib,
  pkgs,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.packages;
  shared = import ./shared.nix {
    inherit pkgs lib config;
  };
  inherit (shared)
    mkPkgConfigPath
    waylandLibs
    rustNativeLibs
    rustNativePkgConfig
    wryDesktopLibs
    wryDesktopPkgConfig
    tauriLibs
    tauriPkgConfig
    gtkLibs
    gtkPkgConfig
    webkitGtkSessionVars
    ;
in
{
  imports = [
    ./ides.nix
    ./c.nix
    ./python.nix
    ./ai.nix
    ./vcs.nix
    ./js.nix
    ./jvm.nix
    ./rust.nix
    ./dioxus.nix
    ./tauri.nix
    ./gtk.nix
    ./dotnet.nix
    ./go.nix
  ];

  config = lib.mkMerge [
    (lib.mkIf
      (cfg.enable && (cfg.dioxus.enable || cfg.tauri.enable || config.${namespace}.artcraft.enable))
      {
        home.sessionVariables =
          {
            XDG_DATA_DIRS = webkitGtkSessionVars.XDG_DATA_DIRS;
          }
          // lib.optionalAttrs (cfg.dioxus.enable || cfg.tauri.enable) (
            removeAttrs webkitGtkSessionVars [ "XDG_DATA_DIRS" ]
            // {
              # mold/cc need this at link time for -lxdo (libxdo ships inside xdotool).
              LIBRARY_PATH = lib.makeSearchPath "lib" (if cfg.tauri.enable then tauriLibs else wryDesktopLibs);
            }
          );
      }
    )

    # Single assignments so rust/gtk/wayland/dioxus/tauri groups don't clash under mkMerge.
    (lib.mkIf
      (cfg.enable && (cfg.rust.enable || cfg.gtk.enable || cfg.dioxus.enable || cfg.tauri.enable))
      {
        home.sessionVariables.PKG_CONFIG_PATH = mkPkgConfigPath (
          lib.optionals cfg.rust.enable ([ pkgs.openssl.dev ] ++ rustNativePkgConfig)
          ++ lib.optionals cfg.gtk.enable gtkPkgConfig
          ++ lib.optionals cfg.dioxus.enable wryDesktopPkgConfig
          ++ lib.optionals cfg.tauri.enable tauriPkgConfig
        );
      }
    )

    (lib.mkIf
      (
        cfg.enable
        && (
          cfg.wayland.enable || cfg.gtk.enable || cfg.rust.enable || cfg.dioxus.enable || cfg.tauri.enable
        )
      )
      {
        home.sessionVariables.LD_LIBRARY_PATH = lib.makeLibraryPath (
          lib.optionals (cfg.wayland.enable || cfg.gtk.enable || cfg.rust.enable) (
            if cfg.rust.enable then rustNativeLibs else waylandLibs
          )
          ++ lib.optionals cfg.gtk.enable gtkLibs
          ++ lib.optionals cfg.dioxus.enable wryDesktopLibs
          ++ lib.optionals cfg.tauri.enable tauriLibs
        );
      }
    )
  ];
}
