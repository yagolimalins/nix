#
# dotnet.nix — System .NET env (pairs with HM mine.packages.dotnet)
#
# DOTNET_ROOT / tools PATH and nix-ld libraries for unpatched .NET binaries.
# The SDK itself is installed by the Home Manager dotnet package group.
#
{
  config,
  lib,
  pkgs,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.dotnet;
in
{
  options.${namespace}.dotnet.enable = lib.mkEnableOption "system .NET session env and nix-ld libraries";

  config = lib.mkIf cfg.enable {
    environment.sessionVariables = {
      DOTNET_ROOT = "${pkgs.dotnet-sdk_10}";
      PATH = [ "$HOME/.dotnet/tools" ];
    };

    programs.nix-ld.libraries = with pkgs; [
      dotnet-sdk_10
      stdenv.cc.cc
      openssl
      zlib
      curl
      icu
    ];
  };
}
