# Package group: dotnet.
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
  config = lib.mkIf (on "dotnet") {
    home.packages = with pkgs; [
      dotnet-sdk_10
      dotnet-ef
    ];
  };
}
