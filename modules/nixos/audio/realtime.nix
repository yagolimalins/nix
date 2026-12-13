# Realtime privileges (audio & RT threads).
{
  config,
  lib,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.audio;
in
{
  config = lib.mkIf cfg.enable {
    ############################################################
    # Realtime privileges (audio & RT threads)
    ############################################################

    security.rtkit.enable = true;

    security.pam.loginLimits = [
      {
        domain = "@audio";
        type = "-";
        item = "rtprio";
        value = "95";
      }
      {
        domain = "@audio";
        type = "-";
        item = "memlock";
        value = "unlimited";
      }
      {
        domain = "@realtime";
        type = "-";
        item = "rtprio";
        value = "95";
      }
      {
        domain = "@realtime";
        type = "-";
        item = "memlock";
        value = "unlimited";
      }
    ];
  };
}
