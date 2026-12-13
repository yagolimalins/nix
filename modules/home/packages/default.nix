# User package orchestrator (mine.packages.*). Groups default to off; set each
# explicitly in homes/common.nix (must list every name in lib.mine.packageGroupNames).
#
# Group names and descriptions: lib.mine.packageGroups (lib/packages.nix).
# Custom flake derivations (numix-square-storm, …): top-level packages/.
{
  config,
  lib,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.packages;
  packageGroups = lib.${namespace}.packageGroups;
  groupNames = lib.${namespace}.packageGroupNames;
in
{
  # groups/dev uses dev.nix (not default.nix) so Snowfall does not also load
  # it via recursive modules/home/**/default.nix discovery.
  imports = [
    ./groups/system.nix
    ./groups/desktop.nix
    ./groups/dev/dev.nix
    ./groups/flutter.nix
    ./groups/apps.nix
    ./groups/media.nix
  ];

  options.${namespace}.packages = {
    enable = lib.mkEnableOption "user package orchestrator (direnv + default groups)";
  }
  // lib.mapAttrs (_: description: {
    enable = lib.mkEnableOption description;
  }) packageGroups;

  config = lib.mkIf cfg.enable {
    ${namespace}.packages = lib.genAttrs groupNames (_: {
      enable = lib.mkDefault false;
    });

    programs.direnv = {
      enable = true;
      silent = true;
      nix-direnv.enable = true;
    };
  };
}
