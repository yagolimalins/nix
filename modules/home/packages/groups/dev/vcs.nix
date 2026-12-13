# Package group: vcs.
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
  config = lib.mkIf (on "vcs") {
    home.packages = with pkgs; [
      git
      gh
      gitui
    ];
  };
}
