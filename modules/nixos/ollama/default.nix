#
# ollama.nix — Local Ollama service
#
# Enabled but not wanted by multi-user.target — start with
# `sudo systemctl start ollama` when needed. Independent of HM mine.packages.ai.
#
{
  config,
  lib,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.ollama;
in
{
  options.${namespace}.ollama.enable = lib.mkEnableOption "local Ollama service (manual start)";

  config = lib.mkIf cfg.enable {
    services.ollama.enable = true;

    # Ollama does not autostart on boot — start manually when needed.
    systemd.services.ollama.wantedBy = lib.mkForce [ ];
  };
}
