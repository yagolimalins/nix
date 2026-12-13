# Package group: gtk.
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
  config = lib.mkIf (on "gtk") {
    home.packages = shared.gtkLibs;
  };
}
