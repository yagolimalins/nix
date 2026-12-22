#
# noctalia — Desktop shell (Quickshell / noctalia-qs)
#
# Autostarted by mine.umbriel. Bar, launcher, notifications, lock, wallpaper.
#
{
  config,
  lib,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.noctalia;
  palette = lib.${namespace}.palette;
in
{
  imports = [
    ./shell.nix
    ./lockscreen.nix
    ./bar.nix
    ./plugins.nix
  ];

  options.${namespace}.noctalia.enable =
    lib.mkEnableOption "Noctalia shell (bar, launcher, notifications, lock, wallpaper)";

  config = lib.mkIf cfg.enable {
    programs.noctalia = {
      enable = true;
      # Autostart from Umbriel general.autostart — not a systemd user unit.
      systemd.enable = false;

      # Same WhiteSur colors as mine.theme / Umbriel chrome.
      customPalettes.mine-storm = lib.${namespace}.mkNoctaliaStormPalette palette;
    };
  };
}
