#
# dns.nix — Resolver and network-wide ad blocking
#
# AdGuard Home listens on 127.0.0.1:5335 as the upstream (DoH to
# Cloudflare/Quad9); systemd-resolved points every lookup at it. Its web
# UI is on 127.0.0.1:9000.
#
# Domains = ["~."] is required: without it, resolved still uses the
# DHCP nameserver on the default-route link (e.g. the home router) for
# general lookups, so ads bypass AdGuard even though Global DNS is set.
# More-specific routing domains (Tailscale MagicDNS) still win.
#
{
  config,
  lib,
  pkgs,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.dns;
in
{
  options.${namespace}.dns.enable = lib.mkEnableOption "AdGuard Home + systemd-resolved";

  config = lib.mkIf cfg.enable {
    services.adguardhome = {
      enable = true;
      mutableSettings = true;
      settings = {
        http.address = "127.0.0.1:9000";
        dns = {
          bind_host = "127.0.0.1";
          port = 5335;
          bootstrap_dns = [
            "1.1.1.1"
            "9.9.9.9"
          ];
          upstream_dns = [
            "https://dns.cloudflare.com/dns-query"
            "https://dns10.quad9.net/dns-query"
          ];
        };
        # iQIYI/iq.com: blocklists sinkhole video + anti-fraud hosts (HAR: amp4/cooksdk → 0.0.0.0).
        user_rules = [
          "@@||data.video.iq.com^$important"
          "@@||pcw-data.video.iqiyi.com^$important"
          "@@||security.iq.com^$important"
        ];
      };
    };

    services.resolved = {
      enable = true;
      settings.Resolve = {
        DNS = "127.0.0.1:5335";
        DNSSEC = "false";
        Domains = [ "~." ];
      };
    };

    # Split-DNS for the corporate network whose DHCP omits internal routing
    # domains: when 10.83.0.30/31 is active on a link, route *.sistemafiea.com.br,
    # *.si.int and *.al.senai.br to it while keeping general lookups on AdGuard (~.).
    # *.al.senai.br is split-horizon: names such as gerenciamento.al.senai.br
    # exist only on 10.83.0.30/31 (NXDOMAIN on public DNS / AdGuard).
    networking.networkmanager.dispatcherScripts = [
      {
        type = "basic";
        source = pkgs.writeShellScript "fiea-split-dns" ''
          iface="$1"
          action="$2"

          case "$action" in
            up|dhcp4-change|vpn-up) ;;
            *) exit 0 ;;
          esac

          dns="''${IP4_NAMESERVERS:-} $(${pkgs.systemd}/bin/resolvectl dns "$iface" 2>/dev/null || true)"
          case " $dns " in
            *" 10.83.0.30 "*|*" 10.83.0.31 "*)
              ${pkgs.systemd}/bin/resolvectl domain "$iface" "~sistemafiea.com.br" "~si.int" "~al.senai.br"
              ;;
          esac
        '';
      }
    ];
  };
}
