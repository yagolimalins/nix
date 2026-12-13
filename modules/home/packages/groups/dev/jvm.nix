# Package group: jvm.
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
  config = lib.mkIf (on "jvm") {
    home.packages = [ pkgs.maven ];
  };
}
