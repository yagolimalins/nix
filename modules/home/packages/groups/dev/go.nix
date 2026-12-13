# Package group: go.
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
  config = lib.mkIf (on "go") {
    home.packages = with pkgs; [
      go
      gopls
    ];
  };
}
