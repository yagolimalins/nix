{ namespace, ... }:

{
  imports = [ ./hardware-configuration.nix ];

  networking.hostName = "desktop";

  # Flatpak daemon for HM ArtCraft (yago/carla); keep off hosts that do not need it.
  ${namespace}.artcraft.enable = true;
}
