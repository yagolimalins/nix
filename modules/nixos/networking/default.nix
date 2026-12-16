#
# networking.nix — NetworkManager
#
# Hostname is set per-system in systems/x86_64-linux/<host>/default.nix;
# DNS is delegated to systemd-resolved (see dns.nix — AdGuard upstream
# plus Domains=~. so DHCP link DNS does not bypass the blocker).
# Keep nm-connection-editor only. The upstream package also autostarts
# nm-applet via etc/xdg/autostart — drop that; Noctalia owns the network UI.
#
{
  config,
  lib,
  pkgs,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.networking;
  # symlinkJoin keeps nm-connection-editor's RPATH into networkmanagerapplet.
  nmConnectionEditor = pkgs.symlinkJoin {
    name = "nm-connection-editor";
    paths = [ pkgs.networkmanagerapplet ];
    postBuild = ''
      rm -f $out/bin/nm-applet \
            $out/share/applications/nm-applet.desktop \
            $out/etc/xdg/autostart/nm-applet.desktop
    '';
  };
in
{
  options.${namespace}.networking.enable = lib.mkEnableOption "NetworkManager (systemd-resolved DNS)";

  config = lib.mkIf cfg.enable {
    networking.networkmanager = {
      enable = true;
      dns = "systemd-resolved";
      plugins = with pkgs; [ networkmanager-openvpn ];
    };

    environment.systemPackages = [ nmConnectionEditor ];
  };
}
