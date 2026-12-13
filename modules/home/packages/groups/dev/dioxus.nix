# Package group: dioxus.
{
  config,
  lib,
  pkgs,
  namespace,
  ...
}:

let
  on = lib.${namespace}.packageGroupOn config.${namespace}.packages;
  shared = import ./shared.nix {
    inherit pkgs lib config;
  };
in
{
  config = lib.mkIf (on "dioxus") {
    # dioxus-cli and deno both ship `bin/dx` — prefer Dioxus.
    home.packages = [
      (lib.hiPrio pkgs.dioxus-cli)
      pkgs.wasm-bindgen-cli
      pkgs.binaryen
      pkgs.lld
      pkgs.gsettings-desktop-schemas
    ]
    ++ shared.wryDesktopLibs;
  };
}
