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
  };
}
