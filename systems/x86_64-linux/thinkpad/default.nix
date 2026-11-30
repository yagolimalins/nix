{ lib, namespace, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./custom.nix
    # Must match `umbriel outputs` Config name (includes serial) or position is ignored.
    (lib.${namespace}.dualMonitorHostModuleDesc "LG Electronics LG HDR WFHD 0x0001372E")
  ];

  networking.hostName = "thinkpad";

  # Flatpak daemon for HM ArtCraft (yago/carla); keep off hosts that do not need it.
  ${namespace}.artcraft.enable = true;
}
