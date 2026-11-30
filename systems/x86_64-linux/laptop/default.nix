{ lib, namespace, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./custom.nix
    (lib.${namespace}.dualMonitorHostModule "HDMI-A-1")
  ];

  networking.hostName = "laptop";

  # Flatpak daemon for HM ArtCraft (yago/carla); keep off hosts that do not need it.
  ${namespace}.artcraft.enable = true;
}
