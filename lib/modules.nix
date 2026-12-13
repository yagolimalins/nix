# Module enable helpers merged into lib.${namespace} by Snowfall Lib.
{ lib, ... }:

{
  # `[ "audio" "boot" ]` → `{ audio.enable = true; boot.enable = true; }`
  enable-modules =
    names:
    lib.genAttrs names (_: {
      enable = true;
    });

  # `{ virtualisation = false; audio = true; … }` → `{ virtualisation.enable = false; … }`
  # Keep disabled stacks in the map so re-enable is a boolean flip (systems/common.nix).
  modulesFromToggles = lib.mapAttrs (_: enable: { inherit enable; });
}
